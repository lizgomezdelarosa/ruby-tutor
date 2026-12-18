class ChallengeProgress < ApplicationRecord
  belongs_to :user
  belongs_to :challenge
  has_one :next_challenge, class_name: "Challenge", foreign_key: :source_progress_id, dependent: :nullify

  # Guarda la revisión. Devuelve true solo la primera vez que se completa el ejercicio.
  def save_review(answer, result, from_chat = false)
    if result["completed"]
      user.chats.where(challenge: challenge).each do |chat|
        chat.update(completed: true)
      end
    end

    return false if completed
    return false if from_chat && !result["completed"]

    self.answer = answer
    self.feedback = result["feedback"]
    if result["completed"]
      self.completed = true
      self.completed_at = Time.current
    end
    save
    completed
  end
end
