puts "Cleaning database..."
Message.destroy_all
Chat.destroy_all
Challenge.destroy_all
User.destroy_all

puts "Creating user..."
user = User.create!(
  name: "Berenice",
  email: "berenice@test.com",
  password: "123456"
)

puts "Creating challenges..."
Challenge.create!(
  user: user,
  title: "HTML Basics",
  instructions: "Learn the fundamentals of HTML",
  level: "Beginner",
  topic: "HTML"
)

Challenge.create!(
  user: user,
  title: "CSS Basics",
  instructions: "Learn how to style a webpage",
  level: "Beginner",
  topic: "CSS"
)

Challenge.create!(
  user: user,
  title: "JavaScript Basics",
  instructions: "Learn JavaScript fundamentals",
  level: "Beginner",
  topic: "JavaScript"
)

puts "Done! #{User.count} user, #{Challenge.count} challenges"
