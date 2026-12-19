require "test_helper"

class ChallengesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "editor@example.org", password: "test-password")
    @challenge = @user.challenges.create!(title: "Suma", instructions: "Suma dos números", level: "Inicial")
  end

  test "visitors can read instructions without an editor" do
    get challenge_path(@challenge)
    assert_response :success
    assert_select ".challenge-instructions", "Suma dos números"
    assert_select "#challenge-review-form", count: 0
  end

  test "signing in returns the owner to the private exercise" do
    progress = @user.challenge_progresses.create!(challenge: @challenge)
    exercise = @user.challenges.create!(title: "Privado", instructions: "Suma tres números",
                                        level: "Inicial", source_progress: progress)
    get challenge_path(exercise)
    assert_redirected_to new_user_session_path
    post user_session_path, params: { user: { email: @user.email, password: "test-password" } }
    assert_redirected_to challenge_path(exercise)
    follow_redirect!
    assert_select "h1", exercise.title
  end

  test "unavailable exercises return to the list without exposing private content" do
    owner = User.create!(email: "owner@example.org", password: "test-password")
    progress = owner.challenge_progresses.create!(challenge: @challenge)
    exercise = owner.challenges.create!(title: "Privado", instructions: "Suma tres números",
                                        level: "Inicial", source_progress: progress)
    sign_in @user
    [exercise.id, -1].each do |id|
      get challenge_path(id)
      assert_redirected_to challenges_path
      assert flash[:alert].present?
    end
  end

  test "editor provides a fallback and handles blank submissions" do
    sign_in @user
    get challenge_path(@challenge)
    assert_select "form[data-ruby-editor-key-value='ruby-tutor:#{@user.id}:#{@challenge.id}:answer'] textarea[name=answer][required]"
    post review_challenge_path(@challenge), params: { answer: " " }
    assert_response :unprocessable_entity
    assert_select ".challenge-review[role=alert]"
  end

  test "a partial review error leaves the chat and editor untouched" do
    sign_in @user
    post review_challenge_path(@challenge), params: { answer: " " }, as: :turbo_stream
    assert_response :unprocessable_entity
    assert_select "turbo-stream[action=update][target='review-feedback']", count: 1
    assert_select "#challenge-review-form", count: 0
  end
end
