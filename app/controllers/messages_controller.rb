class MessagesController < ApplicationController
  before_action :authenticate_user!

  def create
    @chat = current_user.chats.find(params[:chat_id])
    @progress = current_user.challenge_progresses.find_or_create_by!(challenge: @chat.challenge)
    return redirect_to chat_path(@chat) if @chat.closed_for?(@progress)

    @message = @chat.messages.build(message_params)
    @message.role = "user"
    return render "chats/show", status: :unprocessable_entity unless @message.save

    history = @chat.messages.where.not(id: @message.id).order(:id).pluck(:role, :content)
    result = ChallengeReviewer.new(@chat.challenge, @message.content, history: history).call
    @progress.record_review(@message.content, result, chat: @chat)
    flash[:celebrate] = true if result["completed"]
    @chat.messages.create!(role: "assistant", content: result["feedback"])
    redirect_to chat_path(@chat), status: :see_other
  rescue ChallengeAi::InvalidResult
    @chat.messages.create!(role: "assistant", content: "No pude revisar tu mensaje. Inténtalo de nuevo.")
    redirect_to chat_path(@chat), status: :see_other
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
