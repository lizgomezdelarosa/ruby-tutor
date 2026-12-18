class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :challenge
  has_many :messages, dependent: :destroy

  def closed_for?(progress)
    return false unless progress&.completed?

    # Los chats nuevos permiten practicar sin perder el logro anterior.
    completed? || progress.completed_at.nil? || created_at <= progress.completed_at
  end
end
