class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :song

  validates :user_id, uniqueness: { scope: :song_id, message: "already favorited this song" }

  scope :recent, -> { order(created_at: :desc) }
end
