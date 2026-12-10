class ChallengesController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update]

  def index
    @challenges = Challenge.all
  end

  def show
    @challenge = Challenge.find(params[:id])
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
