class SearchHistory < ApplicationRecord
  belongs_to :user
  belongs_to :song

  validates :searched_at, presence: true

  scope :recent, -> { order(searched_at: :desc) }
  scope :last_week, -> { where("searched_at >= ?", 1.week.ago) }
end
