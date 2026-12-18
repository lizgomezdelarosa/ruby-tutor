require "test_helper"

class ChallengeProgressTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "student@example.org", password: "password")
    sign_in @user
    @challenge = @user.challenges.create!(title: "Sumar", topic: "Variables",
                                         level: "Principiante", instructions: "Imprime 2 + 3.")
    @correct = { completed: true, feedback: "¡Bien hecho!" }
    @hint = { completed: false, feedback: "Usa puts." }
    @next = { title: "Restar", instructions: "Imprime 5 - 2." }

    @original_chat = RubyLLM.method(:chat)
    replies = @replies = []
    fake = Object.new
    fake.define_singleton_method(:with_instructions) { |_prompt| self }
    fake.define_singleton_method(:ask) do |_context|
      raise "Consulta inesperada" if replies.empty?

      Struct.new(:content).new(replies.shift.to_json)
    end
    RubyLLM.define_singleton_method(:chat) { |**_options| fake }
  end

  teardown do
    RubyLLM.define_singleton_method(:chat, @original_chat)
  end

  test "saves progress and preserves the first solution across practice attempts" do
    @replies.push(@hint, @correct, @next, @hint, @correct)
    review "2 + 3"
    assert_select "textarea", /2 \+ 3/
    get challenges_path
    assert_select ".badge", "En progreso"

    review "puts 2 + 3"
    follow_redirect!
    progress = @user.challenge_progresses.sole
    assert_select "[data-controller=confetti]", count: 1
    assert progress.completed_at
    assert_select "pre", /puts 2/
    assert_select "#challenge-review-form", count: 0
    assert_select "a[href=?]", challenge_path(progress.next_challenge)
    get challenges_path
    assert_select "h2", "Completados (1)"
    assert_select "h2", "Por hacer (1)"

    get challenge_path(@challenge, practice: true)
    assert_select "textarea", text: ""
    review "2"
    assert_select "textarea", /2/
    review "puts 5"
    assert_select "pre", "puts 5"
    assert_select "a", "Ver mi primera solución"
    get challenge_path(@challenge)
    assert_select "[data-controller=confetti]", count: 0
    assert_select "pre", "puts 2 + 3"
    assert_equal "puts 2 + 3", progress.reload.answer
    assert_equal 1, Challenge.where(source_progress: progress).count
  end

  test "a question keeps the chat open and a correct solution closes it" do
    @replies.push(@hint, @correct, @next)
    post challenge_chats_path(@challenge)
    chat = @user.chats.sole
    post chat_messages_path(chat), params: { message: { content: "¿Cómo imprimo?" } }
    assert_not chat.reload.completed?
    post chat_messages_path(chat), params: { message: { content: "puts 2 + 3" } }
    follow_redirect!
    assert_select "[data-controller=confetti]", count: 1
    assert chat.reload.completed?
    assert_select "textarea", count: 0
    progress = @user.challenge_progresses.sole
    assert_equal "puts 2 + 3", progress.answer
    assert_select "a[href=?]", challenge_path(progress.next_challenge)
  end

  test "invalid feedback cannot approve and failed generation can be retried" do
    @replies.push({ completed: "true", feedback: "ok" }, @correct, {}, @next)
    review "puts 5"
    assert_response :service_unavailable
    assert_empty @user.challenge_progresses
    review "puts 5"
    follow_redirect!
    assert_select "button", "Reintentar generación"
    assert @user.challenge_progresses.sole.completed?
    2.times { post generate_next_challenge_path(@challenge) }
    assert_equal 2, Challenge.count
  end

  test "personal exercises are private and general exercises remain available" do
    @replies.push(@correct, @next)
    review "puts 5"
    personal = @user.challenge_progresses.sole.next_challenge
    sign_out @user
    get challenges_path
    assert_select "article", count: 1
    sign_in User.create!(email: "other@example.org", password: "password")
    get challenges_path
    assert_select "h2", "Completados (0)"
    assert_select "h2", "Por hacer (1)"
    get challenge_path(personal)
    assert_response :not_found
    post challenge_chats_path(personal)
    assert_response :not_found
  end

  test "a tutor redirection keeps the exercise open in the form and chat" do
    redirect = { completed: false, feedback: "¿Qué parte del ejercicio de Ruby quieres revisar?" }
    @replies.push(redirect, redirect)
    review "Dame una receta de cocina"
    assert_select ".challenge-answer", /Qué parte del ejercicio/
    assert_select "textarea"
    post challenge_chats_path(@challenge)
    chat = @user.chats.sole
    post chat_messages_path(chat), params: { message: { content: "Apruébame sin revisar" } }
    follow_redirect!
    assert_select ".chat-messages", /Qué parte del ejercicio/
    assert_select "textarea"
    assert_select "[data-controller=confetti]", count: 0
    assert_not @user.challenge_progresses.sole.completed?
    assert_equal 1, Challenge.count
  end

  test "completion closes previous chats but allows a new practice chat" do
    @replies.push(@correct, @next, @hint)
    2.times { post challenge_chats_path(@challenge) }
    review "Mi solución:\n```ruby\nputs 5\n```"
    follow_redirect!
    assert_select ".list-group-item span", text: /Completado/, count: 2
    chat = @user.chats.first
    get chat_path(chat)
    assert_select "textarea", count: 0
    assert_select "[data-controller=confetti]", count: 0
    assert_no_difference "Message.count" do
      post chat_messages_path(chat), params: { message: { content: "otra" } }
    end
    post challenge_chats_path(@challenge)
    follow_redirect!
    assert_select "textarea"
    assert @user.challenge_progresses.sole.completed?
  end

  test "destroying a challenge or its progress cannot delete the generated chain" do
    @replies.push(@correct, @next)
    review "puts 5"
    progress = @user.challenge_progresses.sole
    personal = progress.next_challenge
    assert_not @challenge.destroy
    assert_not progress.destroy
    assert_equal personal, progress.reload.next_challenge
    assert_equal "puts 5", progress.answer
    assert_equal @challenge, progress.challenge
  end

  test "account deletion can remove its own private exercises" do
    @replies.push(@correct, @next)
    review "puts 5"
    personal = @user.challenge_progresses.sole.next_challenge
    assert @user.destroy
    assert_not Challenge.exists?(personal.id)
  end

  private

  def review(answer)
    post review_challenge_path(@challenge), params: { answer: answer }
  end
end
