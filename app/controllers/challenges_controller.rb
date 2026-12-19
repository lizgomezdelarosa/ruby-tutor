class ChallengesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_challenge, only: [:show, :review, :generate_next]

  def index
    @challenges = Challenge.visible_to(current_user).order(:id)

    if user_signed_in?
      @last_assessment = current_user.assessments.last
      @pending = []
      @completed = []
      @challenges.each do |challenge|
        progress = challenge.progress_for(current_user)
        if progress && progress.completed
          @completed << challenge
        else
          @pending << challenge
        end
      end
    end
  end

  def show
    if @progress && !@progress.completed
      @answer = @progress.answer
      @feedback = @progress.feedback
    end
  end

  def review
    @answer = params[:answer]
    if @answer.blank?
      @review_error = "Escribe tu respuesta antes de pedir una revisión."
      render_feedback(:unprocessable_entity)
      return
    end

    result = AiTutor.review(@challenge, @answer)
    if result.nil?
      @review_error = "Ruby Tutor no pudo revisar tu respuesta. Inténtalo de nuevo."
      render_feedback(:service_unavailable)
      return
    end

    if @progress.nil?
      @progress = ChallengeProgress.create(user: current_user, challenge: @challenge)
    end
    @feedback = result["feedback"]
    @repeat_success = @progress.completed && result["completed"]
    first_time = @progress.save_review(@answer, result)
    AiTutor.next_challenge(@progress) if first_time

    if !result["completed"]
      render_feedback
    elsif request.format.turbo_stream?
      flash.now[:celebrate] = true
      @practice = false
      render turbo_stream: turbo_stream.update("exercise", partial: "challenges/workspace")
    elsif @repeat_success
      flash.now[:celebrate] = true
      flash.now[:mascot] = "¡Lo lograste de nuevo! 🎉"
      render :show
    else
      flash[:celebrate] = true
      flash[:mascot] = "¡Lo lograste! 🎉 Ejercicio completado."
      redirect_to challenge_path(@challenge), status: :see_other
    end
  end

  def generate_next
    AiTutor.next_challenge(@progress) if @progress && @progress.completed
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

  def render_feedback(status = :ok)
    respond_to do |format|
      format.html { render :show, status: status }
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("review-feedback", partial: "challenges/feedback"), status: status
      end
    end
  end

  def set_challenge
    @challenge = Challenge.visible_to(current_user).find_by(id: params[:id])
    unless @challenge
      return authenticate_user! unless user_signed_in?

      redirect_to challenges_path, alert: "Este ejercicio no está disponible para tu cuenta.", status: :see_other
      return
    end

    if user_signed_in?
      @chats = current_user.chats.where(challenge: @challenge)
      @progress = @challenge.progress_for(current_user)
      @practice = params[:practice] == "true" || action_name == "review"
    end
  end

  def challenge_params
    params.require(:challenge).permit(:title, :instructions, :level, :topic)
  end
end
