class AssessmentsController < ApplicationController
  before_action :authenticate_user!

  def new
    @assessment = current_user.assessments.build
  end

  def create
    @assessment = current_user.assessments.build(assessments_params)

    if @assessment.save
      redirect_to root_path, notice: "Evaluación guardada exitosamente!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def assessments_params
    params.require(:assessment).permit(
      :question_1, # rubocop:disable Naming/VariableNumber
      :question_2, # rubocop:disable Naming/VariableNumber
      :question_3, # rubocop:disable Naming/VariableNumber
       :question_4, # rubocop:disable Naming/VariableNumber
      :question_5, # rubocop:disable Naming/VariableNumber
     )
  end
end
