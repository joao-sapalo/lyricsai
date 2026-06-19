class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @search_histories = current_user.search_histories.recent.includes(song: :lyrics).limit(5)
    @favorites = current_user.favorites.recent.includes(:song).limit(6)
    @playlists = current_user.playlists.recent.limit(4)
    @recommendations = RecommendationService.new(current_user).personalized(limit: 6)
    @popular_songs = Song.popular.limit(6)
  end
end
