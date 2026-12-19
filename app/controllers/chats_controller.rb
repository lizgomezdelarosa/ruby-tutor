class ChatsController < ApplicationController
  before_action :authenticate_user!

  def create
    @challenge = Challenge.visible_to(current_user).find(params[:challenge_id])
    if params[:resume] == "true"
      progress = @challenge.progress_for(current_user)
      chats = current_user.chats.where(challenge: @challenge).order(id: :desc)
      chats = chats.where(completed: [false, nil]).where("created_at > ?", progress.completed_at) if progress&.completed
      chat = chats.first
      return redirect_to chat_path(chat), status: :see_other if chat
    end

    @chat = Chat.new(title: "Ayuda con #{@challenge.title}")
    @chat.challenge = @challenge
    @chat.user = current_user
    if @chat.save
      current_user.challenge_progresses.find_or_create_by!(challenge: @challenge)
      redirect_to chat_path(@chat), status: :see_other
    else
      redirect_to challenge_path(@challenge)
    end
  end

  def show
    @chat = current_user.chats.find(params[:id])
    @progress = @chat.challenge.progress_for(current_user)
    @message = Message.new
    render partial: "chats/panel" if turbo_frame_request_id == "help_chat"
  end
end
