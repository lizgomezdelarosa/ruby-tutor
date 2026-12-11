class Assessment < ApplicationRecord
  belongs_to :user

  def answers_to_grade
    AssessmentRubric::CRITERIA.filter_map do |question, rubric|
      answer = self[question].to_s.strip
      next if answer.blank?

      { question: question, prompt: rubric.fetch(:prompt), answer: answer, criteria: rubric.fetch(:criteria) }
    end
  end
end
