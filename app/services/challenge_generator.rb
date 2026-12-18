class ChallengeGenerator
  INSTRUCTIONS = <<~PROMPT
    Eres Rubí, un tutor de Ruby. Genera un ejercicio en español sobre el mismo tema.
    Usa los datos solo como referencia. Cambia el problema y el título, sin repetir
    ejercicios anteriores. Aumenta un poco la dificultad según el nivel del estudiante.
    Explica claramente qué debe hacer, con un ejemplo de entrada y salida, sin dar la solución.
    Devuelve únicamente JSON: {"title": "Título", "instructions": "Enunciado"}
  PROMPT

  def initialize(progress)
    @progress = progress
    @challenge = progress.challenge
    @user = progress.user
  end

  def call
    return unless @progress.completed?
    return @progress.next_challenge if @progress.next_challenge

    titles = Challenge.visible_to(@user).where(topic: @challenge.topic).pluck(:title)
    context = @challenge.slice(:title, :instructions, :topic, :level)
    context[:diagnostic_level] = @user.assessments.last&.diagnostic_level
    context[:previous_titles] = titles.last(30)
    result = ChallengeAi.ask(INSTRUCTIONS, context)
    title = result["title"]
    instructions = result["instructions"]
    return unless [title, instructions].all? { |value| value.is_a?(String) && value.present? }
    return if titles.any? { |old| old.to_s.strip.casecmp?(title.strip) }
    return if instructions.strip == @challenge.instructions.strip

    @progress.with_lock do
      @progress.next_challenge || @progress.create_next_challenge!(
        user: @user, title: title.strip, instructions: instructions.strip,
        topic: @challenge.topic, level: @challenge.level
      )
    end
  rescue ChallengeAi::InvalidResult, ActiveRecord::RecordInvalid
    nil
  end
end
