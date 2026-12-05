class CreateAssessments < ActiveRecord::Migration[8.1]
  def change
    create_table :assessments do |t|
      t.text :question
      t.integer :score
      t.string :level
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
