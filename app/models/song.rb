class Song < ApplicationRecord
  has_many :lyrics, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :playlist_songs, dependent: :destroy
  has_many :playlists, through: :playlist_songs
  has_many :search_histories, dependent: :destroy
  has_many :recommendations, dependent: :destroy

  validates :spotify_id, presence: true, uniqueness: true
  validates :title, :artist, presence: true
  validates :duration, numericality: { greater_than: 0, allow_nil: true }
  validates :release_year, numericality: {
    only_integer: true,
    allow_nil: true,
    greater_than: 1900,
    less_than_or_equal_to: Date.today.year + 1
  }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_artist, ->(artist) { where("LOWER(artist) LIKE ?", "%#{artist.downcase}%") }
  scope :by_title, ->(title) { where("LOWER(title) LIKE ?", "%#{title.downcase}%") }
  scope :popular, -> { left_joins(:favorites).group(:id).order(Arel.sql("COUNT(favorites.id) DESC")) }

  def to_s
    "#{title} - #{artist}"
  end
end
