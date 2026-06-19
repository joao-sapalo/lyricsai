class PlaylistsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_playlist, only: %i[show edit update destroy add_song remove_song]

  def index
    @playlists = current_user.playlists.recent.includes(:songs)
  end

  def show
    @songs = @playlist.songs
  end

  def new
    @playlist = current_user.playlists.build
  end

  def create
    @playlist = current_user.playlists.build(playlist_params)

    if @playlist.save
      redirect_to @playlist, notice: "Playlist created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @playlist.update(playlist_params)
      redirect_to @playlist, notice: "Playlist updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @playlist.destroy
    redirect_to playlists_path, notice: "Playlist deleted"
  end

  def add_song
    song = Song.find(params[:song_id])
    @playlist.songs << song unless @playlist.songs.include?(song)
    redirect_to @playlist, notice: "Song added to playlist"
  end

  def remove_song
    song = @playlist.songs.find(params[:song_id])
    @playlist.songs.delete(song)
    redirect_to @playlist, notice: "Song removed from playlist"
  end

  private

  def set_playlist
    @playlist = current_user.playlists.find(params[:id])
  end

  def playlist_params
    params.require(:playlist).permit(:name, :description)
  end
end
