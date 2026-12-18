class MessagesController < ApplicationController
  before_action :authenticate_user!

  SYSTEM_PROMPT = "Eres Ruby Tutor, un tutor de Ruby para principiantes. Ayuda al estudiante a resolver el ejercicio paso a paso, con preguntas y pistas, sin darle la solución completa. Responde en español, de forma corta y en texto simple, sin Markdown."

  def create
    @chat = current_user.chats.find(params[:chat_id])
    @challenge = @chat.challenge
    @message = Message.new(message_params)
    @message.chat = @chat
    @message.role = "user"

    if @message.save
      begin
        instructions = "#{SYSTEM_PROMPT}\n\nEjercicio: #{@challenge.title}\n#{@challenge.instructions}"
        @ruby_llm_chat = RubyLLM.chat(protocol: :chat_completions)
        build_conversation_history
        response = @ruby_llm_chat.with_instructions(instructions).ask(@message.content)
        Message.create(role: "assistant", content: response.content, chat: @chat)
      rescue StandardError
        Message.create(role: "assistant", content: "Uy, no pude responder en este momento. Intenta de nuevo en un minuto.", chat: @chat)
      end
      redirect_to chat_path(@chat)
    else
      render "chats/show", status: :unprocessable_entity
    end
  end

  private

  def build_conversation_history
    @chat.messages.each do |message|
      next if message.id == @message.id
      @ruby_llm_chat.add_message(role: message.role, content: message.content)
    end
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
