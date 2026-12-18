class ChallengesController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :review]

  REVIEW_INSTRUCTIONS = <<~PROMPT
    Eres Ruby Tutor, un tutor de Ruby para principiantes. Revisa la respuesta del estudiante.
    Explica en español qué funciona, qué debería corregir y dale una pista para mejorar.
    No le des la solución completa. Responde en texto simple, sin Markdown.
  PROMPT

  def index
    @challenges = Challenge.all
    @last_assessment = current_user.assessments.last if user_signed_in?
  end

  def show
    @challenge = Challenge.find(params[:id])
    if user_signed_in?
      @chats = current_user.chats.where(challenge: @challenge)
    end
  end

  def review
    @challenge = Challenge.find(params[:id])
    @chats = current_user.chats.where(challenge: @challenge)
    @answer = params[:answer]

    if @answer.blank?
      @review_error = "Escribe tu respuesta antes de pedir una revisión."
      render :show, status: :unprocessable_entity
    else
      begin
        prompt = "Ejercicio: #{@challenge.title}\n#{@challenge.instructions}\n\nRespuesta del estudiante:\n#{@answer}"
        chat = RubyLLM.chat(protocol: :chat_completions).with_instructions(REVIEW_INSTRUCTIONS)
        @feedback = chat.ask(prompt).content
        render :show
      rescue StandardError
        @review_error = "Ruby Tutor no pudo revisar tu respuesta. Inténtalo de nuevo."
        render :show, status: :service_unavailable
      end
    end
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
    @challenge = current_user.challenges.find(params[:id])
  end

  def update
    @challenge = current_user.challenges.find(params[:id])
    if @challenge.update(challenge_params)
      redirect_to challenge_path(@challenge)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def challenge_params
    params.require(:challenge).permit(:title, :instructions, :level, :topic)
  end
end
