class AssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new
    @assessment = current_user.assessments.build
  end

  def create
    @assessment = current_user.assessments.build(assessments_params)

    if @assessment.save
      notice = "Evaluación guardada."

      begin
        scores = AssessmentGrader.new(@assessment).call
        @assessment.update!(score: scores.values.sum, question_scores: scores) if scores
      rescue AssessmentGrader::InvalidResult, RubyLLM::ConfigurationError,
             RubyLLM::Error, Faraday::Error
        notice = "Evaluación guardada. La calificación queda pendiente."
      end

      flash[:mascot] = "¡Terminaste el test! 🎉 Vamos a practicar Ruby a tu ritmo."
      redirect_to assessment_path(@assessment), notice: notice
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @assessment = current_user.assessments.find(params[:id])
    @answered_count = @assessment.answers_to_grade.size
    @topic_scores = @assessment.topic_scores
    @recommended_challenge = @assessment.recommended_challenge
  end

  private

  def assessments_params
    params.require(:assessment).permit(
      :question_1, # rubocop:disable Naming/VariableNumber
      :question_2, # rubocop:disable Naming/VariableNumber
      :question_3, # rubocop:disable Naming/VariableNumber
      :question_4, # rubocop:disable Naming/VariableNumber
      :question_5 # rubocop:disable Naming/VariableNumber
    )
  end
end
