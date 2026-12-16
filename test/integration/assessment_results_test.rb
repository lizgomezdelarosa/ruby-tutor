require "test_helper"

class AssessmentResultsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(email: "student@example.org", password: "password")
    sign_in @user
    @arrays = @user.challenges.create!(title: "Duplicar", topic: "Arrays", level: "Principiante", instructions: "Duplica los valores.")
  end

  test "grades by question even when results arrive out of order" do
    assessment = @user.assessments.build(question_1: "5", question_3: "map")
    grader = AssessmentGrader.new(assessment)
    scores = grader.send(:score_from, '{"results":[{"question":"question_3","points":0},{"question":"question_1","points":2}]}', %w[question_1 question_3])
    assessment.update!(question_scores: scores, score: scores.values.sum)
    get assessment_path(assessment)
    assert_response :success
    assert_select ".topic-row", count: 5
    assert_select ".topic-row", /Arrays.*Vamos a practicar/m
    assert_select ".topic-row", /Métodos.*Por descubrir/m
    assert_select "a[href=?]", challenge_path(@arrays)
  end

  test "skips unavailable topics and recommends unanswered topics before completed ones" do
    assessment = @user.assessments.build(question_scores: { question_1: 0 })
    assert_equal @arrays, assessment.recommended_challenge
    assessment.question_scores["question_3"] = 2
    assert_nil assessment.recommended_challenge
  end

  test "previous results have no invented breakdown" do
    get assessment_path(@user.assessments.create!(question_1: "5", score: 2))
    assert_response :success
    assert_select ".topic-row", count: 0
  end
end
