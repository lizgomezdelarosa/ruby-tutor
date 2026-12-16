class AddQuestionScoresToAssessments < ActiveRecord::Migration[8.1]
  def change
    add_column :assessments, :question_scores, :jsonb, default: {}, null: false
  end
end
