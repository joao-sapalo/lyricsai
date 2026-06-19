require "rails_helper"

RSpec.describe Favorite, type: :model do
  describe "validations" do
    subject { build(:favorite) }

    it { is_expected.to validate_uniqueness_of(:user_id).scoped_to(:song_id).with_message("already favorited this song") }
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:song) }
  end

  describe "scopes" do
    let!(:user) { create(:user) }
    let!(:song1) { create(:song) }
    let!(:song2) { create(:song) }
    let!(:favorite1) { create(:favorite, user: user, song: song1, created_at: 1.hour.ago) }
    let!(:favorite2) { create(:favorite, user: user, song: song2, created_at: 2.hours.ago) }

    describe ".recent" do
      it "orders by created_at descending" do
        expect(Favorite.recent).to eq([ favorite1, favorite2 ])
      end
    end
  end

  describe "factory" do
    it "has a valid factory" do
      expect(build(:favorite)).to be_valid
    end
  end
end
