require "rails_helper"

RSpec.describe Playlist, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(200) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:playlist_songs).dependent(:destroy) }
    it { is_expected.to have_many(:songs).through(:playlist_songs) }
  end

  describe "scopes" do
    let!(:playlist1) { create(:playlist, updated_at: 1.day.ago) }
    let!(:playlist2) { create(:playlist, updated_at: 2.days.ago) }

    describe ".recent" do
      it "orders by updated_at descending" do
        expect(Playlist.recent).to eq([ playlist1, playlist2 ])
      end
    end
  end

  describe "factory" do
    it "has a valid factory" do
      expect(build(:playlist)).to be_valid
    end
  end
end
