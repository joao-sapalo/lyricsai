class TranslationService
  SUPPORTED_LANGUAGES = %w[pt en es fr].freeze

  def translate(text, source_language, target_language)
    return text if source_language == target_language
    return nil if text.blank?
    return nil unless SUPPORTED_LANGUAGES.include?(target_language)

    translation = fetch_gemini_translation(text, source_language, target_language)

    if translation.nil?
      Rails.logger.warn("[TranslationService] Translation failed for #{source_language} -> #{target_language}")
    end

    translation
  end

  private

  def fetch_gemini_translation(text, source_language, target_language)
    GeminiService.new.generate_content(
      "Translate the following lyrics from #{source_language} to #{target_language}. " \
      "Preserve the original meaning, rhythm, and poetic structure. Return only the translated text:\n\n#{text}",
      temperature: 0.3
    )
  end
end
