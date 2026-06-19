require "rails_helper"

RSpec.describe Song, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:spotify_id) }
    it { is_expected.to validate_uniqueness_of(:spotify_id) }
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:artist) }
    it { is_expected.to validate_numericality_of(:duration).is_greater_than(0).allow_nil }
    it do
      is_expected.to validate_numericality_of(:release_year)
        .only_integer.allow_nil.is_greater_than(1900)
        .is_less_than_or_equal_to(Date.today.year + 1)
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:lyrics).dependent(:destroy) }
    it { is_expected.to have_many(:favorites).dependent(:destroy) }
    it { is_expected.to have_many(:playlist_songs).dependent(:destroy) }
    it { is_expected.to have_many(:playlists).through(:playlist_songs) }
    it { is_expected.to have_many(:search_histories).dependent(:destroy) }
    it { is_expected.to have_many(:recommendations).dependent(:destroy) }
  end

  describe "scopes" do
    let!(:song1) { create(:song, title: "Zebra", created_at: 1.day.ago) }
    let!(:song2) { create(:song, title: "Alpha", created_at: 2.days.ago) }
    let!(:song3) { create(:song, title: "Beta", artist: "Artist Beta") }

    describe ".recent" do
      it "orders by created_at descending" do
        expect(Song.recent).to eq([ song3, song1, song2 ])
      end
    end

    describe ".by_artist" do
      it "returns songs matching the artist name (case insensitive)" do
        results = Song.by_artist("beta")
        expect(results).to include(song3)
        expect(results).not_to include(song1)
      end
    end

    describe ".popular" do
      let!(:popular_song) { create(:song) }
      let!(:unpopular_song) { create(:song) }
      let!(:user1) { create(:user) }
      let!(:user2) { create(:user) }

      before do
        create(:favorite, user: user1, song: popular_song)
        create(:favorite, user: user2, song: popular_song)
      end

      it "orders by favorites count descending" do
        expect(Song.popular.first).to eq(popular_song)
      end
    end
  end

  describe "#to_s" do
    it "returns title - artist" do
      song = build(:song, title: "My Song", artist: "My Artist")
      expect(song.to_s).to eq("My Song - My Artist")
    end
  end

  describe "factory" do
    it "has a valid factory" do
      expect(build(:song)).to be_valid
    end
  end
end
