class ChallengesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :load_challenge, only: [:show, :review, :generate_next]

  def index
    @challenges = Challenge.visible_to(current_user).order(:id)
    return unless user_signed_in?

    @last_assessment = current_user.assessments.last
    @progresses = current_user.challenge_progresses.index_by(&:challenge_id)
    @completed, @pending = @challenges.partition do |challenge|
      @progresses[challenge.id]&.completed?
    end
  end

  def show
    return unless @progress && !@progress.completed?

    @answer = @progress.answer
    @feedback = @progress.feedback
  end

  def review
    @answer = params[:answer].to_s
    if @answer.blank?
      @review_error = "Escribe tu respuesta antes de pedir una revisión."
      return render :show, status: :unprocessable_entity
    end

    result = ChallengeReviewer.new(@challenge, @answer).call
    @progress ||= current_user.challenge_progresses.find_or_create_by!(challenge: @challenge)
    @repeat_success = @progress.completed? && result["completed"]
    @progress.record_review(@answer, result)
    @feedback = result["feedback"]

    return render :show unless result["completed"]

    if @repeat_success
      flash.now[:celebrate] = true
      flash.now[:mascot] = "¡Lo lograste de nuevo! 🎉"
      render :show
    else
      flash[:celebrate] = true
      flash[:mascot] = "¡Lo lograste! 🎉 Ejercicio completado."
      redirect_to challenge_path(@challenge), status: :see_other
    end
  rescue ChallengeAi::InvalidResult
    @review_error = "Ruby Tutor no pudo revisar tu respuesta. Inténtalo de nuevo."
    render :show, status: :service_unavailable
  end

  def generate_next
    raise ActiveRecord::RecordNotFound unless @progress&.completed?

    ChallengeGenerator.new(@progress).call
    redirect_to challenge_path(@challenge), status: :see_other
  end

  def new
    @challenge = Challenge.new
  end

  def create
    @challenge = Challenge.new(challenge_params)
    @challenge.user = current_user
    if @challenge.save
      redirect_to challenge_path(@challenge)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @challenge = current_user.challenges.where(source_progress_id: nil).find(params[:id])
  end

  def update
    @challenge = current_user.challenges.where(source_progress_id: nil).find(params[:id])
    if @challenge.update(challenge_params)
      redirect_to challenge_path(@challenge)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def load_challenge
    @challenge = Challenge.visible_to(current_user).find(params[:id])
    return unless user_signed_in?

    @chats = current_user.chats.where(challenge: @challenge)
    @progress = current_user.challenge_progresses.find_by(challenge: @challenge)
    @practice = params[:practice] == "true" || action_name == "review"
  end

  def challenge_params
    params.require(:challenge).permit(:title, :instructions, :level, :topic)
  end
end
