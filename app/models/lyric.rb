class Lyric < ApplicationRecord
  belongs_to :song

  validates :content, presence: true
  validates :language, presence: true
  validates :synced, inclusion: { in: [ true, false ] }

  scope :by_language, ->(language) { where(language: language) }
  scope :synced, -> { where(synced: true) }
  scope :primary, -> { by_language("en").or(by_language("original")) }
end
