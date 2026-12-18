class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  before_destroy :unlink_personal_challenges
  has_many :challenge_progresses, dependent: :destroy
  has_many :assessments, dependent: :destroy
  has_many :challenges, dependent: :destroy
  has_many :chats, dependent: :destroy

  private

  # Solo durante la baja de la cuenta, dentro de la transacción de destroy.
  def unlink_personal_challenges
    challenges.where.not(source_progress_id: nil).update_all(source_progress_id: nil)
    challenge_progresses.reset
  end
end
