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
        score = AssessmentGrader.new(@assessment).call
        @assessment.update!(score: score) unless score.nil?
      rescue AssessmentGrader::InvalidResult, RubyLLM::ConfigurationError,
             RubyLLM::Error, Faraday::Error
        notice = "Evaluación guardada. La calificación queda pendiente."
      end

      redirect_to assessment_path(@assessment), notice: notice
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @assessment = current_user.assessments.find(params[:id])
    @answered_count = @assessment.answers_to_grade.size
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
