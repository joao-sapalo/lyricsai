require "rails_helper"

RSpec.describe "Songs", type: :request do
  let!(:songs) { create_list(:song, 3) }

  describe "GET /songs" do
    it "returns a successful response" do
      get songs_path
      expect(response).to have_http_status(:ok)
    end

    it "renders the index template" do
      get songs_path
      expect(response).to render_template(:index)
    end

    it "assigns @songs" do
      get songs_path
      expect(assigns(:songs)).to be_present
    end

    it "returns popular songs when no query is present" do
      get songs_path
      expect(assigns(:songs)).to match_array(songs)
    end
  end

  describe "GET /songs/:id" do
    let(:song) { songs.first }

    it "returns a successful response" do
      get song_path(song)
      expect(response).to have_http_status(:ok)
    end

    it "renders the show template" do
      get song_path(song)
      expect(response).to render_template(:show)
    end

    it "assigns @song" do
      get song_path(song)
      expect(assigns(:song)).to eq(song)
    end

    context "when song does not exist" do
      it "returns a not found status" do
        get song_path(id: 9999)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
