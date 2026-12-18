class Challenge < ApplicationRecord
  belongs_to :user
  belongs_to :source_progress, class_name: "ChallengeProgress", optional: true
  has_many :challenge_progresses, dependent: :restrict_with_error
  has_many :chats, dependent: :destroy

  validates :title, presence: true
  validates :instructions, presence: true
  validates :level, presence: true

  def self.visible_to(user)
    general = where(source_progress_id: nil)
    user ? general.or(where(user: user)) : general
  end
end
