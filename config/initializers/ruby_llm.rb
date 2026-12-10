RubyLLM.configure do |config|
  config.openai_api_key = ENV["OPEN_AI"]
  config.default_model = "gpt-4o-mini"
end
