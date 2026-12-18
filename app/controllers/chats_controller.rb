class ChatsController < ApplicationController
  before_action :authenticate_user!

  def create
    @challenge = Challenge.visible_to(current_user).find(params[:challenge_id])
    @chat = Chat.new(title: "Ayuda con #{@challenge.title}")
    @chat.challenge = @challenge
    @chat.user = current_user
    if @chat.save
      current_user.challenge_progresses.find_or_create_by!(challenge: @challenge)
      redirect_to chat_path(@chat)
    else
      redirect_to challenge_path(@challenge)
    end
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @progress = current_user.challenge_progresses.find_by(challenge: @chat.challenge)
    @message = Message.new
  end
end
