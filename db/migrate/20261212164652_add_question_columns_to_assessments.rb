class AddQuestionColumnsToAssessments < ActiveRecord::Migration[8.1]
  def up
    add_column :assessments, :question_1, :text, if_not_exists: true
    add_column :assessments, :question_2, :text, if_not_exists: true
    add_column :assessments, :question_3, :text, if_not_exists: true
    add_column :assessments, :question_4, :text, if_not_exists: true
    add_column :assessments, :question_5, :text, if_not_exists: true
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
