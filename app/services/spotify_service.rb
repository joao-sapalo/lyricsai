class SpotifyService
  include HTTParty
  base_uri "https://api.spotify.com/v1"

  def initialize
    @access_token = fetch_access_token
  end

  def search(query, type: "track", limit: 10)
    response = self.class.get("/search", {
      query: { q: query, type: type, limit: limit },
      headers: authorization_header
    })

    handle_response(response) do |data|
      data["tracks"]["items"].map { |item| parse_track(item) }
    end
  end

  def track(track_id)
    response = self.class.get("/tracks/#{track_id}", {
      headers: authorization_header
    })

    handle_response(response) { |data| parse_track(data) }
  end

  def artist(artist_id)
    response = self.class.get("/artists/#{artist_id}", {
      headers: authorization_header
    })

    handle_response(response) do |data|
      {
        id: data["id"],
        name: data["name"],
        genres: data["genres"],
        popularity: data["popularity"],
        image_url: data.dig("images", 0, "url")
      }
    end
  end

  def album_tracks(album_id)
    response = self.class.get("/albums/#{album_id}/tracks", {
      headers: authorization_header
    })

    handle_response(response) do |data|
      data["items"].map { |item| parse_track(item) }
    end
  end

  private

  def fetch_access_token
    response = HTTParty.post("https://accounts.spotify.com/api/token", {
      headers: { "Content-Type" => "application/x-www-form-urlencoded" },
      body: {
        grant_type: "client_credentials",
        client_id: ENV.fetch("SPOTIFY_CLIENT_ID"),
        client_secret: ENV.fetch("SPOTIFY_CLIENT_SECRET")
      }
    })

    response["access_token"]
  end

  def authorization_header
    { "Authorization" => "Bearer #{@access_token}" }
  end

  def handle_response(response)
    if response.success?
      yield(response.parsed_response)
    else
      Rails.logger.error("[SpotifyService] Error: #{response.code} - #{response.body}")
      nil
    end
  end

  def parse_track(item)
    {
      spotify_id: item["id"],
      title: item["name"],
      artist: item.dig("artists", 0, "name"),
      album: item.dig("album", "name"),
      cover_url: item.dig("album", "images", 0, "url"),
      duration: item["duration_ms"],
      release_year: item.dig("album", "release_date")&.to_date&.year,
      popularity: item["popularity"]
    }
  end
end
