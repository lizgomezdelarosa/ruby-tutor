class CreateChallengeProgresses < ActiveRecord::Migration[8.1]
  def change
    create_table :challenge_progresses do |t|
      t.references :user, null: false, foreign_key: true
      t.references :challenge, null: false, foreign_key: true
      t.text :answer
      t.text :feedback
      t.boolean :completed, default: false, null: false
      t.datetime :completed_at
      t.timestamps
      t.index [:user_id, :challenge_id], unique: true
    end

    add_reference :challenges, :source_progress,
                  foreign_key: { to_table: :challenge_progresses }, index: { unique: true }
  end
end
