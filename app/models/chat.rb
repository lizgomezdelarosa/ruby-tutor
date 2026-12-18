class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :challenge
  has_many :messages, dependent: :destroy

  def closed_for?(progress)
    return false if progress.nil? || !progress.completed

    # Un chat creado después de completar el ejercicio sirve para volver a practicar
    completed || created_at <= progress.completed_at
  end
end
