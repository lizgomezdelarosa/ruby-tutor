class Assessment < ApplicationRecord
  belongs_to :user

  def answers_to_grade
    AssessmentRubric::CRITERIA.filter_map do |question, rubric|
      answer = self[question].to_s.strip
      next if answer.blank?

      { question: question, prompt: rubric.fetch(:prompt), answer: answer, criteria: rubric.fetch(:criteria) }
    end
  end

  def topic_scores
    return {} if question_scores.empty?

    AssessmentRubric::CRITERIA.to_h do |question, rubric|
      [rubric.fetch(:topic), question_scores[question.to_s]]
    end
  end

  def recommended_challenge
    topics = topic_scores.reject { |_, points| points == 2 }
    return if topics.empty?

    # Start with assessed gaps, then offer unanswered topics in test order.
    ordered = [0, 1, nil].flat_map { |points| topics.keys.select { |topic| topics[topic] == points } }
    Challenge.visible_to(user)
             .where.not(id: user.challenge_progresses.where(completed: true).select(:challenge_id))
             .in_order_of(:topic, ordered).order(:id).first
  end

  def diagnostic_level
    return "Nivel por determinar" if score.nil? || answers_to_grade.size < 4

    case score
    when 0..3 then "Principiante"
    when 4..7 then "En Práctica"
    when 8..10 then "Fundamentos Sólidos"
    end
  end
end
