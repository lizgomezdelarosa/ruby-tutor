module AssessmentsHelper
  def topic_emoji(topic)
    {
      "Variables" => "📦",
      "Condicionales" => "🔀",
      "Arrays" => "📚",
      "Métodos" => "⚙️",
      "Depuración" => "🐛"
    }.fetch(topic, "💎")
  end

  def topic_status(points)
    case points
    when 2 then "🟢 ¡Lo tienes!"
    when 1 then "🟡 ¡Casi lo tienes!"
    when 0 then "🟠 Vamos a practicar"
    else "⚪ Por descubrir"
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
    return "💎 ¡Ya diste el primer paso!" if answered_count < 4
    return "💎 Tu resultado" if score.nil?

    case score
    when 0..3 then "🌱 ¡Todo gran viaje comienza aquí!"
    when 4..7 then "🔥 ¡Vas por muy buen camino!"
    when 8..9 then "🚀 ¡Estás imparable!"
    when 10 then "🏆 ¡Lo lograste!"
    end
  end

  def assessment_message(score, answered_count)
    return "¡Sigamos descubriendo tus habilidades en Ruby!" if answered_count < 4
    return if score.nil?

    case score
    when 0..3 then "Vamos a construir tus bases en Ruby paso a paso."
    when 4..7 then "Ya tienes buenas bases. ¡Sigamos practicando!"
    when 8..9 then "¡Tienes unos fundamentos increíbles! ¿Vamos por más?"
    when 10 then "¡Puntuación perfecta! Es hora de nuevos desafíos."
    end
  end

  def tutor_message(topic)
    {
      "Variables" => "¡Todo empieza guardando un poquito de información!",
      "Condicionales" => "¡Es hora de enseñarle a Ruby a tomar decisiones!",
      "Arrays" => "¡Vamos a poner un poco de orden en esos datos!",
      "Métodos" => "¡Escribamos código que podamos usar una y otra vez!",
      "Depuración" => "¡Ponte tu sombrero de detective! Tenemos un bug que resolver."
    }.fetch(topic, "¡Tengo un nuevo desafío para ti!")
  end
end
