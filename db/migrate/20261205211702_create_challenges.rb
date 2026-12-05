class CreateChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :challenges do |t|
      t.string :title
      t.text :instructions
      t.string :level
      t.string :topic
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
