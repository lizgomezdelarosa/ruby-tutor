class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :assessments, dependent: :destroy
  has_many :challenges, dependent: :destroy
  has_many :chats, dependent: :destroy
end
