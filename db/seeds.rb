user = User.first

if user.nil?
  puts "No hay usuarios todavía. Regístrate primero en la app y vuelve a correr rails db:seed."
else
  puts "Quitando ejercicios viejos..."
  Challenge.where(topic: ["HTML", "CSS", "JavaScript"]).destroy_all

  puts "Creando ejercicios de Ruby..."
  Challenge.find_or_create_by!(
    user: user,
    title: "Variables",
    instructions: "Crea una variable nombre con tu nombre y otra edad con tu edad. Luego imprime: Hola, me llamo ... y tengo ... años.",
    level: "Principiante",
    topic: "Variables"
  )

  Challenge.find_or_create_by!(
    user: user,
    title: "Condicionales",
    instructions: "Escribe un programa que reciba una nota y muestre Aprobado si es 60 o más, y Por revisar si es menor.",
    level: "Principiante",
    topic: "Condicionales"
  )

  Challenge.find_or_create_by!(
    user: user,
    title: "Arrays",
    instructions: "Dado el array frutas = ['manzana', 'pera', 'uva'], imprime cada fruta en mayúsculas usando each.",
    level: "Principiante",
    topic: "Arrays"
  )

  Challenge.find_or_create_by!(
    user: user,
    title: "Métodos",
    instructions: "Crea un método par? que reciba un número y devuelva true si es par y false si es impar.",
    level: "En Práctica",
    topic: "Métodos"
  )

  Challenge.find_or_create_by!(
    user: user,
    title: "Un saludo sin errores",
    instructions: "Prueba nombre = nil y luego nombre = \"Ana\". Haz que el saludo muestre Hola, visitante o Hola, Ana según el valor.",
    level: "En Práctica",
    topic: "Depuración"
  )

  puts "¡Listo! #{Challenge.count} ejercicios."
end
