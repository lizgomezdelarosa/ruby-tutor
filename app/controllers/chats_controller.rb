class ChatsController < ApplicationController
  before_action :authenticate_user!

  def create
    @challenge = Challenge.find(params[:challenge_id])
    @chat = Chat.new(title: "Ayuda con #{@challenge.title}")
    @chat.challenge = @challenge
    @chat.user = current_user
    if @chat.save
      redirect_to chat_path(@chat)
    else
      redirect_to challenge_path(@challenge)
    end
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @message = Message.new
  end

  def update
    @chat = current_user.chats.find(params[:id])
    @chat.update(completed: true)
    redirect_to challenge_path(@chat.challenge), notice: "¡Ejercicio completado! 🎉"
  end
end
