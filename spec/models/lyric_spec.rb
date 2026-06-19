require "rails_helper"

RSpec.describe Lyric, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }
    it { is_expected.to validate_presence_of(:language) }
    it { is_expected.to allow_value(true, false).for(:synced) }
    it { is_expected.not_to allow_value(nil).for(:synced) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:song) }
  end

  describe "scopes" do
    let!(:song) { create(:song) }
    let!(:en_lyric) { create(:lyric, song: song, language: "en", synced: true) }
    let!(:original_lyric) { create(:lyric, song: song, language: "original", synced: false) }
    let!(:es_lyric) { create(:lyric, song: song, language: "es", synced: false) }

    describe ".by_language" do
      it "returns lyrics for the given language" do
        expect(Lyric.by_language("en")).to contain_exactly(en_lyric)
        expect(Lyric.by_language("es")).to contain_exactly(es_lyric)
      end
    end

    describe ".synced" do
      it "returns only synced lyrics" do
        expect(Lyric.synced).to contain_exactly(en_lyric)
      end
    end

    describe ".primary" do
      it "returns lyrics with language en or original" do
        expect(Lyric.primary).to contain_exactly(en_lyric, original_lyric)
      end
    end
  end

  describe "factory" do
    it "has a valid factory" do
      expect(build(:lyric)).to be_valid
    end
  end
end
