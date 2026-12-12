puts "Limpiando la base de datos..."
Message.destroy_all
Chat.destroy_all
Challenge.destroy_all
User.destroy_all

puts "Creando usuario..."
user = User.create!(
  name: "Berenice",
  email: "berenice@test.com",
  password: "123456"
)

puts "Creando ejercicios..."
Challenge.create!(
  user: user,
  title: "Fundamentos de HTML",
  instructions: "Aprende los fundamentos de HTML",
  level: "Principiante",
  topic: "HTML"
)

Challenge.create!(
  user: user,
  title: "Fundamentos de CSS",
  instructions: "Aprende a dar estilo a una página web",
  level: "Principiante",
  topic: "CSS"
)

Challenge.create!(
  user: user,
  title: "Fundamentos de JavaScript",
  instructions: "Aprende los fundamentos de JavaScript",
  level: "Principiante",
  topic: "JavaScript"
)

puts "¡Listo! #{User.count} usuario, #{Challenge.count} ejercicios creados."
