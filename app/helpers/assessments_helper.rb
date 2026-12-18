module AssessmentsHelper
  def topic_status(points)
    case points
    when 2 then "¡Lo tienes!"
    when 1 then "Casi lo tienes"
    when 0 then "Vamos a practicar"
    else "Sin responder"
    end
  end

  def topic_status_class(points)
    case points
    when 2 then "status-success"
    when 1 then "status-practice"
    when 0 then "status-improve"
    else "status-pending"
    end
  end

  def assessment_title(score, answered_count)
    return "¡Ya diste el primer paso!" if answered_count < 4
    return "Tu resultado" if score.nil?

    case score
    when 0..3 then "Aquí empieza tu camino en Ruby"
    when 4..7 then "¡Vas por buen camino!"
    when 8..9 then "¡Muy bien!"
    when 10 then "¡Puntaje perfecto! 🎉"
    end
  end

  def assessment_message(score, answered_count)
    return "Responde más preguntas para conocer tu nivel." if answered_count < 4
    return if score.nil?

    case score
    when 0..3 then "Vamos a construir tus bases en Ruby paso a paso."
    when 4..7 then "Ya tienes buenas bases. Sigamos practicando."
    when 8..9 then "Tienes buenos fundamentos. Ahora vamos con ejercicios más difíciles."
    when 10 then "Respondiste todo bien. Es hora de nuevos ejercicios."
    end
  end

  def tutor_message(topic)
    {
      "Variables" => "Empecemos por guardar y cambiar valores en variables.",
      "Condicionales" => "Vamos a practicar cómo tomar decisiones con if y else.",
      "Arrays" => "Vamos a practicar cómo trabajar con listas de datos.",
      "Métodos" => "Vamos a practicar cómo escribir métodos que puedas reutilizar.",
      "Depuración" => "Vamos a practicar cómo encontrar y corregir errores."
    }.fetch(topic, "Te recomiendo este ejercicio.")
  end
end
