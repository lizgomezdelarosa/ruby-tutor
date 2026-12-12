class Message < ApplicationRecord
  belongs_to :chat

  MAX_USER_MESSAGES = 10

  validates :content, presence: true
  validate :user_message_limit, if: -> { role == "user" }

  private

  def user_message_limit
    return unless chat.messages.where(role: "user").count >= MAX_USER_MESSAGES

    errors.add(:content,
               "Solo puedes enviar #{MAX_USER_MESSAGES} preguntas por chat. Inicia un chat nuevo desde el challenge.")
  end
end
