class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat = current_user.chats.find(params[:chat_id])
    @progress = current_user.challenge_progresses.find_or_create_by(challenge: @chat.challenge)
    if @chat.closed_for?(@progress)
      redirect_to chat_path(@chat)
      return
    end

    @message = Message.new(message_params)
    @message.chat = @chat
    @message.role = "user"

    if @message.save
      history = @chat.messages.where.not(id: @message.id)
      result = AiTutor.review(@chat.challenge, @message.content, history)

      if result
        first_time = @progress.save_review(@message.content, result, true)
        AiTutor.next_challenge(@progress) if first_time
        flash[:celebrate] = true if result["completed"]
        Message.create(role: "assistant", content: result["feedback"], chat: @chat)
      else
        Message.create(role: "assistant", content: "Uy, no pude responder en este momento. Intenta de nuevo.", chat: @chat)
      end
      redirect_to chat_path(@chat), status: :see_other
    else
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
