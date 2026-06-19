class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    @favorites = current_user.favorites.recent.includes(:song)
  end

  def destroy
    @favorite = current_user.favorites.find(params[:id])
    @favorite.destroy
    flash[:notice] = "Removed from favorites"
    redirect_to favorites_path
  end
end
