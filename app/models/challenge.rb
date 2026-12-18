class Challenge < ApplicationRecord
  belongs_to :user
  has_many :chats, dependent: :destroy

  validates :title, presence: true
  validates :instructions, presence: true
  validates :level, presence: true
end
