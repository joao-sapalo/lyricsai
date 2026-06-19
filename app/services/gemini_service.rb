class GeminiService
  include HTTParty
  base_uri "https://generativelanguage.googleapis.com/v1beta"

  def initialize(model: "gemini-2.0-flash")
    @model = model
    @api_key = ENV.fetch("GEMINI_API_KEY")
  end

  def generate_content(prompt, system_instruction: nil, response_json: false, temperature: 0.5)
    body = build_request_body(prompt, system_instruction, response_json, temperature)

    response = self.class.post(
      "/models/#{@model}:generateContent?key=#{@api_key}",
      headers: { "Content-Type" => "application/json" },
      body: body.to_json
    )

    handle_response(response, response_json)
  rescue StandardError => e
    Rails.logger.error("[GeminiService] Error: #{e.message}")
    nil
  end

  private

  def build_request_body(prompt, system_instruction, response_json, temperature)
    body = {
      contents: [
        { parts: [ { text: prompt } ] }
      ],
      generationConfig: {
        temperature: temperature,
        responseMimeType: response_json ? "application/json" : "text/plain"
      }
    }

    if system_instruction
      body[:systemInstruction] = {
        parts: [ { text: system_instruction } ]
      }
    end

    body
  end

  def handle_response(response, response_json)
    return nil unless response.success?

    text = response.dig("candidates", 0, "content", "parts", 0, "text")
    return nil if text.blank?

    if response_json
      clean_json = text.strip
      clean_json = clean_json.delete_prefix("```json").delete_prefix("```").delete_suffix("```").strip
      JSON.parse(clean_json).deep_symbolize_keys
    else
      text
    end
  rescue JSON::ParserError => e
    Rails.logger.error("[GeminiService] JSON parse error: #{e.message}")
    nil
  end
end
