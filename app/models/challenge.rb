class Challenge < ApplicationRecord
  belongs_to :user
  belongs_to :source_progress, class_name: "ChallengeProgress", optional: true
  has_many :challenge_progresses, dependent: :destroy
  has_many :chats, dependent: :destroy

  validates :title, presence: true
  validates :instructions, presence: true
  validates :level, presence: true

  # Los ejercicios generales y los que la IA creó para este usuario
  def self.visible_to(user)
    if user
      where(source_progress_id: nil).or(where(user: user))
    else
      where(source_progress_id: nil)
    end
  end

  def progress_for(user)
    challenge_progresses.find_by(user: user)
  end
end
