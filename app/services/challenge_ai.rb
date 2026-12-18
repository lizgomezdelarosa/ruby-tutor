class ChallengeAi
  class InvalidResult < StandardError; end

  def self.ask(instructions, context)
    response = RubyLLM.chat(protocol: :chat_completions)
                      .with_instructions(instructions)
                      .ask(context.to_json)
    content = response.content
    raise InvalidResult unless content.is_a?(String)

    result = JSON.parse(content.strip.delete_prefix("```json").delete_suffix("```"))
    raise InvalidResult unless result.is_a?(Hash)

    result
  rescue JSON::ParserError, RubyLLM::ConfigurationError, RubyLLM::Error, Faraday::Error => e
    Rails.logger.warn("Falló la consulta de ejercicios: #{e.class}")
    raise InvalidResult
  end
end
