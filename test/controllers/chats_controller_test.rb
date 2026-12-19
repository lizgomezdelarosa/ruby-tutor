require "test_helper"

class ChatsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "chat@example.org", password: "test-password")
    @challenge = @user.challenges.create!(title: "Suma", instructions: "Suma dos números", level: "Inicial")
    @headers = { "Turbo-Frame" => "help_chat" }
    sign_in @user
  end

  test "help resumes the latest conversation for this student and exercise" do
    2.times do
      assert_difference("Chat.count", 1) do
        post challenge_chats_path(@challenge), headers: @headers
      end
    end
    latest = @user.chats.last
    other = User.create!(email: "other@example.org", password: "test-password")
    other.chats.create!(challenge: @challenge, title: "Otro estudiante")
    assert_no_difference("Chat.count") do
      post challenge_chats_path(@challenge), params: { resume: true }, headers: @headers
    end
    assert_redirected_to chat_path(latest)
    get chat_path(latest), headers: @headers
    assert_select "turbo-frame#help_chat textarea[name='message[content]']"
    assert_select "a", text: /Chat del/, count: 2
  end

  test "practice starts a fresh conversation and can resume it" do
    old = @user.chats.create!(challenge: @challenge, title: "Anterior")
    @user.challenge_progresses.create!(challenge: @challenge, completed: true, completed_at: Time.current)
    assert_difference("Chat.count", 1) do
      post challenge_chats_path(@challenge), params: { resume: true }, headers: @headers
    end
    assert_no_difference("Chat.count") do
      post challenge_chats_path(@challenge), params: { resume: true }, headers: @headers
    end
    get chat_path(old), headers: @headers
    assert_select "#help_chat textarea", count: 0
  end

  test "invalid messages stay inside the chat frame" do
    chat = @user.chats.create!(challenge: @challenge, title: "Ayuda")
    post chat_messages_path(chat), params: { message: { content: " " } }, headers: @headers
    assert_response :unprocessable_entity
    assert_select "#help_chat [role=alert]"
  end
end
