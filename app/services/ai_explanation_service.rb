class AiExplanationService
  Explanation = Data.define(:summary, :themes, :interpretation, :cultural_context, :emotions)

  def explain(song)
    return nil unless song

    lyrics_text = song.lyrics.primary.first&.content
    return nil if lyrics_text.blank?

    explanation = fetch_explanation(song.title, song.artist, lyrics_text)
    return nil unless explanation

    Explanation.new(
      summary: explanation[:summary],
      themes: explanation[:themes],
      interpretation: explanation[:interpretation],
      cultural_context: explanation[:cultural_context],
      emotions: explanation[:emotions]
    )
  end

  private

  def fetch_explanation(title, artist, lyrics)
    GeminiService.new.generate_content(
      "Song: #{title} by #{artist}\n\nLyrics:\n#{lyrics}",
      system_instruction: <<~PROMPT,
        You are a music analyst expert. Analyze the following song and return a JSON response with:
        - summary: A brief summary of the song (2-3 sentences)
        - themes: Array of main themes (e.g., love, overcoming, motivation, social criticism, etc.)
        - interpretation: Deep analysis of the lyrics' meaning (2-3 paragraphs)
        - cultural_context: Historical or cultural context when the song was released
        - emotions: Array of emotions conveyed by the song

        Respond ONLY with valid JSON, no markdown formatting or code blocks.
      PROMPT
      response_json: true,
      temperature: 0.5
    )
  end
end
