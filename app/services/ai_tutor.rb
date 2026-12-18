class AiTutor
  REVIEW_PROMPT = <<~PROMPT
    Eres Ruby Tutor, un tutor de Ruby para principiantes. Responde en español,
    con palabras sencillas y en texto simple, sin Markdown.
    Si el estudiante hace una pregunta, explícale el concepto y dale una pista.
    Si envía una solución, revisa que cumpla todo lo que pide el ejercicio.
    Si tiene errores o le falta algo, dale una pista sin darle la solución completa.
    Si la solución está bien, felicítalo y explícale por qué funciona.
    Si pregunta algo que no tiene que ver con programación, invítalo a volver al ejercicio.
    Devuelve solo un JSON así: {"completed": false, "feedback": "tu mensaje"}
    completed es true solo cuando la solución está completa y correcta.
  PROMPT

  NEXT_CHALLENGE_PROMPT = <<~PROMPT
    Eres Ruby Tutor, un tutor de Ruby para principiantes. Crea un ejercicio nuevo en español
    sobre el mismo tema del ejercicio anterior, pero un poco más difícil.
    No repitas los ejercicios que ya existen. Explica qué debe hacer el estudiante
    con un ejemplo de entrada y salida, sin dar la solución.
    Devuelve solo un JSON así: {"title": "Título", "instructions": "Enunciado"}
  PROMPT

  def self.review(challenge, answer, messages = [])
    prompt = "Ejercicio: #{challenge.title}\n#{challenge.instructions}\n\n"
    messages.each do |message|
      prompt += "#{message.role}: #{message.content}\n"
    end
    prompt += "\nRespuesta del estudiante:\n#{answer}"

    result = ask(REVIEW_PROMPT, prompt)
    return nil if result.nil?
    return nil unless result["completed"] == true || result["completed"] == false
    return nil if result["feedback"].blank?

    result
  end

  def self.next_challenge(progress)
    return progress.next_challenge if progress.next_challenge

    challenge = progress.challenge
    user = progress.user
    titles = Challenge.visible_to(user).where(topic: challenge.topic).pluck(:title)
    prompt = "Ejercicio anterior: #{challenge.title}\n#{challenge.instructions}\n"
    prompt += "Tema: #{challenge.topic}\nNivel: #{challenge.level}\n"
    prompt += "Ejercicios que ya existen: #{titles.join(', ')}"

    result = ask(NEXT_CHALLENGE_PROMPT, prompt)
    return nil if result.nil? || result["title"].blank? || result["instructions"].blank?
    return nil if titles.include?(result["title"])

    Challenge.create(title: result["title"], instructions: result["instructions"],
                     topic: challenge.topic, level: challenge.level,
                     user: user, source_progress: progress)
  end

  def self.ask(instructions, prompt)
    response = RubyLLM.chat(protocol: :chat_completions).with_instructions(instructions).ask(prompt)
    JSON.parse(response.content.gsub("```json", "").gsub("```", "").strip)
  rescue StandardError
    nil
  end
end
