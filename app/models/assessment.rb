class Assessment < ApplicationRecord
  belongs_to :user

  def answers_to_grade
    AssessmentRubric::CRITERIA.filter_map do |question, rubric|
      answer = self[question].to_s.strip
      next if answer.blank?

      { question: question, prompt: rubric.fetch(:prompt), answer: answer, criteria: rubric.fetch(:criteria) }
    end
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
