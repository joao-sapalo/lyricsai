class HomeController < ApplicationController
  def index
    if user_signed_in?
      redirect_to dashboard_path
    else
      @popular_songs = Song.popular.limit(6)
    end
  end
end
