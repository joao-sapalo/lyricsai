class LyricsProviderService
  def search(title, artist)
    response = fetch_lyrics(title, artist)
    return nil unless response

    {
      content: response["lyrics"],
      language: detect_language(response["lyrics"]),
      synced: response["synced_lyrics"].present?,
      synced_data: response["synced_lyrics"]
    }
  end

  def sync_lyrics(song_id)
    song = Song.find_by(id: song_id)
    return nil unless song

    lyrics = song.lyrics.synced.first
    return nil unless lyrics

    parse_synced_lyrics(lyrics.content)
  end

  def translate_lyrics(lyric_id, target_language)
    lyric = Lyric.find_by(id: lyric_id)
    return nil unless lyric

    TranslationService.new.translate(lyric.content, lyric.language, target_language)
  end

  private

  def fetch_lyrics(title, artist)
    provider = ENV.fetch("LYRICS_PROVIDER", "genius")

    case provider
    when "musixmatch"
      fetch_from_musixmatch(title, artist)
    when "genius"
      fetch_from_genius(title, artist)
    else
      Rails.logger.warn("[LyricsProvider] Unknown provider: #{provider}")
      nil
    end
  end

  def fetch_from_musixmatch(title, artist)
    response = HTTParty.get("https://api.musixmatch.com/ws/1.1/matcher.lyrics.get", {
      query: {
        q_track: title,
        q_artist: artist,
        apikey: ENV.fetch("MUSIXMATCH_API_KEY")
      }
    })

    if response.success? && response.dig("message", "header", "status_code") == 200
      response["message"]["body"]
    else
      Rails.logger.warn("[Musixmatch] Lyrics not found for #{title} - #{artist}")
      nil
    end
  end

  def fetch_from_genius(title, artist)
    response = HTTParty.get("https://api.genius.com/search", {
      query: { q: "#{title} #{artist}" },
      headers: { "Authorization" => "Bearer #{ENV.fetch('GENIUS_ACCESS_TOKEN')}" }
    })

    return nil unless response.success?

    hits = response.dig("response", "hits")
    return nil if hits.blank?

    song_path = hits.first.dig("result", "api_path")
    return nil unless song_path

    song_response = HTTParty.get("https://api.genius.com#{song_path}", {
      headers: { "Authorization" => "Bearer #{ENV.fetch('GENIUS_ACCESS_TOKEN')}" }
    })

    return nil unless song_response.success?

    song_data = song_response.dig("response", "song")
    {
      "lyrics" => song_data.dig("lyrics", "plain"),
      "synced_lyrics" => nil
    }
  end

  def detect_language(text)
    return "en" if text.blank?

    language_patterns = {
      "pt" => /\b(ão|ção|mento|mente|dade|não|que|com|para|uma|por|mais)\b/i,
      "es" => /\b(él|ella|que|con|para|por|más|como|esta|ese)\b/i,
      "fr" => /\b(je|tu|il|elle|nous|vous|ils|elles|que|pas|avec|dans|sur)\b/i,
      "en" => /\b(the|and|you|that|with|from|this|have|your|what|for|are)\b/i
    }

    scores = language_patterns.transform_values { |pattern| text.scan(pattern).size }
    scores.max_by { |_, count| count }&.first || "en"
  end

  def parse_synced_lyrics(content)
    return [] if content.blank?

    content.split("\n").filter_map do |line|
      match = line.match(/\[(\d{2}):(\d{2})\.(\d{2,3})\]\s*(.*)/)
      next unless match

      minutes = match[1].to_i
      seconds = match[2].to_i
      millis = match[3].to_i
      time_in_ms = (minutes * 60_000) + (seconds * 1000) + millis

      { time: time_in_ms, text: match[4] }
    end
  end
end
