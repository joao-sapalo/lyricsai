class Recommendation < ApplicationRecord
  belongs_to :user
  belongs_to :song

  validates :score, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

  scope :by_score, -> { order(score: :desc) }
  scope :top, ->(limit = 10) { by_score.limit(limit) }
end
