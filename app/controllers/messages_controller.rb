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
      history = @chat.messages.where.not(id: @message.id).order(:id)
      result = AiTutor.review(@chat.challenge, @message.content, history)

      if result
        @repeat_success = @progress.completed
        first_time = @progress.save_review(@message.content, result, true)
        AiTutor.next_challenge(@progress) if first_time
        Message.create(role: "assistant", content: result["feedback"], chat: @chat)
        if result["completed"]
          return render_solution(result) if turbo_frame_request_id == "help_chat"
          flash[:celebrate] = true
        end
      else
        Message.create(role: "assistant", content: "Uy, no pude responder en este momento. Intenta de nuevo.", chat: @chat)
      end
      redirect_to chat_path(@chat), status: :see_other
    elsif turbo_frame_request_id == "help_chat"
      render partial: "chats/panel", status: :unprocessable_entity
    else
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def render_solution(result)
    @challenge = @chat.challenge
    @chats = current_user.chats.where(challenge: @challenge)
    @answer = @message.content
    @feedback = result["feedback"]
    flash.now[:celebrate] = true
    render turbo_stream: turbo_stream.update("exercise", partial: "challenges/workspace")
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
