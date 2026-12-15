module AssessmentRubric
  CRITERIA = {
    question_1: { # rubocop:disable Naming/VariableNumber
      topic: "Variables",
      prompt: "1. Variables. ¿Qué imprime puts total si antes escribimos total = 3 y luego total = total + 2? Explica por qué.",
      criteria: [
        "Identifica que se imprime 5.",
        "Explica que total empieza en 3 y aumenta en 2."
      ]
    },
    question_2: { # rubocop:disable Naming/VariableNumber
      topic: "Condicionales",
      prompt: '2. Condicionales. Escribe un if que muestre "Aprobado" cuando nota sea 60 o más y "Por revisar" en los demás casos.',
      criteria: [
        "Usa una condición que incluye el 60, como nota >= 60.",
        'Muestra "Aprobado" cuando se cumple la condición y "Por revisar" en el otro caso.'
      ]
    },
    question_3: { # rubocop:disable Naming/VariableNumber
      topic: "Arrays",
      prompt: "3. Arrays. Dado numeros = [2, 4, 6], ¿cómo crearías un nuevo array con cada número multiplicado por dos?",
      criteria: [
        "Duplica el valor de cada elemento.",
        "Devuelve un array nuevo con [4, 8, 12] en ese orden."
      ]
    },
    question_4: {
      topic: "Métodos",
      prompt: "4. Métodos. Escribe un método par? que reciba un número y devuelva true si es par y false si es impar.",
      criteria: [
        "Define un método par? que recibe un número.",
        "Devuelve true para números pares y false para números impares."
      ]
    },
    question_5: {
      topic: "Depuración",
      prompt: '5. Depuración. ¿Por qué falla puts "Hola, " + nombre si nombre vale nil? ¿Cómo harías que muestre "Hola, visitante" en ese caso?',
      criteria: [
        "Explica que nombre vale nil y que Ruby no puede concatenarlo directamente con un String.",
        'Propone una solución que muestra "Hola, visitante" cuando nombre vale nil.'
      ]
    }
  }.freeze
end
