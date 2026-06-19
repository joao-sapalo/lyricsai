require "rails_helper"

RSpec.describe SpotifyService do
  let(:service) { described_class.new }
  let(:access_token) { "mock_access_token_123" }
  let(:auth_response) { { "access_token" => access_token }.to_json }

  before do
    stub_request(:post, "https://accounts.spotify.com/api/token")
      .to_return(status: 200, body: auth_response, headers: { "Content-Type" => "application/json" })

    allow(ENV).to receive(:fetch).with("SPOTIFY_CLIENT_ID").and_return("fake_client_id")
    allow(ENV).to receive(:fetch).with("SPOTIFY_CLIENT_SECRET").and_return("fake_client_secret")
  end

  describe "#initialize" do
    it "fetches an access token" do
      expect(service.instance_variable_get(:@access_token)).to eq(access_token)
    end

    it "sends the correct request for token" do
      expect(HTTParty).to receive(:post).with(
        "https://accounts.spotify.com/api/token",
        hash_including(
          headers: { "Content-Type" => "application/x-www-form-urlencoded" },
          body: hash_including(grant_type: "client_credentials")
        )
      ).and_call_original

      service
    end
  end

  describe "#search" do
    let(:query) { "test song" }
    let(:track_item) do
      {
        "id" => "abc123",
        "name" => "Test Song",
        "artists" => [ { "name" => "Test Artist" } ],
        "album" => {
          "name" => "Test Album",
          "images" => [ { "url" => "https://example.com/cover.jpg" } ],
          "release_date" => "2020-01-15"
        },
        "duration_ms" => 200_000,
        "popularity" => 75
      }
    end
    let(:search_response) do
      {
        "tracks" => {
          "items" => [ track_item ]
        }
      }.to_json
    end

    before do
      stub_request(:get, "https://api.spotify.com/v1/search")
        .with(
          query: { q: query, type: "track", limit: 10 },
          headers: { "Authorization" => "Bearer #{access_token}" }
        )
        .to_return(status: 200, body: search_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns parsed track data" do
      results = service.search(query)

      expect(results).to be_an(Array)
      expect(results.first).to include(
        spotify_id: "abc123",
        title: "Test Song",
        artist: "Test Artist",
        album: "Test Album",
        duration: 200_000,
        release_year: 2020,
        popularity: 75
      )
    end

    it "sends the correct GET request" do
      expect(service).to receive(:handle_response).and_call_original
      service.search(query)
    end

    context "when the API returns an error" do
      before do
        stub_request(:get, "https://api.spotify.com/v1/search")
          .with(
            query: { q: query, type: "track", limit: 10 },
            headers: { "Authorization" => "Bearer #{access_token}" }
          )
          .to_return(status: 401, body: { error: "Unauthorized" }.to_json, headers: { "Content-Type" => "application/json" })
      end

      it "returns nil" do
        expect(service.search(query)).to be_nil
      end

      it "logs the error" do
        expect(Rails.logger).to receive(:error).with(/\[SpotifyService\] Error: 401/)
        service.search(query)
      end
    end
  end

  describe "#track" do
    let(:track_id) { "track_123" }
    let(:track_response) do
      {
        "id" => track_id,
        "name" => "Specific Track",
        "artists" => [ { "name" => "Specific Artist" } ],
        "album" => {
          "name" => "Specific Album",
          "images" => [ { "url" => "https://example.com/specific.jpg" } ],
          "release_date" => "2022-06-01"
        },
        "duration_ms" => 300_000,
        "popularity" => 80
      }.to_json
    end

    before do
      stub_request(:get, "https://api.spotify.com/v1/tracks/#{track_id}")
        .with(headers: { "Authorization" => "Bearer #{access_token}" })
        .to_return(status: 200, body: track_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns parsed track data" do
      result = service.track(track_id)

      expect(result).to include(
        spotify_id: track_id,
        title: "Specific Track",
        artist: "Specific Artist"
      )
    end
  end

  describe "#artist" do
    let(:artist_id) { "artist_123" }
    let(:artist_response) do
      {
        "id" => artist_id,
        "name" => "Famous Artist",
        "genres" => [ "pop", "rock" ],
        "popularity" => 90,
        "images" => [ { "url" => "https://example.com/artist.jpg" } ]
      }.to_json
    end

    before do
      stub_request(:get, "https://api.spotify.com/v1/artists/#{artist_id}")
        .with(headers: { "Authorization" => "Bearer #{access_token}" })
        .to_return(status: 200, body: artist_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns parsed artist data" do
      result = service.artist(artist_id)

      expect(result).to include(
        id: artist_id,
        name: "Famous Artist",
        genres: contain_exactly("pop", "rock"),
        popularity: 90
      )
    end
  end

  describe "#album_tracks" do
    let(:album_id) { "album_123" }
    let(:album_tracks_response) do
      {
        "items" => [
          {
            "id" => "track_1",
            "name" => "Album Track 1",
            "artists" => [ { "name" => "Album Artist" } ],
            "album" => {
              "name" => "The Album",
              "images" => [ { "url" => "https://example.com/album.jpg" } ],
              "release_date" => "2021-03-10"
            },
            "duration_ms" => 250_000,
            "popularity" => 65
          }
        ]
      }.to_json
    end

    before do
      stub_request(:get, "https://api.spotify.com/v1/albums/#{album_id}/tracks")
        .with(headers: { "Authorization" => "Bearer #{access_token}" })
        .to_return(status: 200, body: album_tracks_response, headers: { "Content-Type" => "application/json" })
    end

    it "returns parsed album tracks" do
      results = service.album_tracks(album_id)

      expect(results).to be_an(Array)
      expect(results.first).to include(
        spotify_id: "track_1",
        title: "Album Track 1"
      )
    end
  end
end
