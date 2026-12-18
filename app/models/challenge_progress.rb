class ChallengeProgress < ApplicationRecord
  belongs_to :user
  belongs_to :challenge
  has_one :next_challenge, class_name: "Challenge", foreign_key: :source_progress_id, dependent: :restrict_with_error

  def record_review(answer, result, chat: nil)
    first_completion = with_lock do
      if result["completed"]
        user.chats.where(challenge: challenge, completed: false).update_all(completed: true)
      end
      next false if completed? || (chat && !result["completed"])

      self.answer = answer
      self.feedback = result["feedback"]
      self.completed = result["completed"]
      self.completed_at = Time.current if completed?
      save!
      completed?
    end

    ChallengeGenerator.new(self).call if first_completion
  end
end
