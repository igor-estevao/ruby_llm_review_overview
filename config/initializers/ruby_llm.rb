RubyLLM.configure do |config|
  config.ollama_api_base = ENV.fetch("OLLAMA_API_BASE", "http://localhost:11434/v1")
  config.request_timeout = ENV.fetch("OLLAMA_REQUEST_TIMEOUT", 120).to_i
end
