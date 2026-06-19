class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :trackable

  has_many :favorites, dependent: :destroy
  has_many :favorite_songs, through: :favorites, source: :song
  has_many :playlists, dependent: :destroy
  has_many :search_histories, dependent: :destroy
  has_many :recommendations, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
end
