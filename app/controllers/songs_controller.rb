class SongsController < ApplicationController
  before_action :authenticate_user!, only: %i[favorite unfavorite]
  before_action :set_song, only: %i[show lyrics favorite unfavorite]

  def index
    if params[:query].present?
      @songs = search_songs(params[:query])
      record_search(@songs.first) if user_signed_in? && @songs.any?
    else
      @songs = Song.popular.limit(20)
    end

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def show
    @lyrics = @song.lyrics.by_language(params[:lang] || "en").first
    @translations = @song.lyrics.where.not(language: "en").limit(3)
    @explanation = cached_explanation
  end

  def lyrics
    @lyric = @song.lyrics.by_language(params[:lang] || "en").first

    respond_to do |format|
      format.html { render partial: "songs/lyrics", locals: { lyric: @lyric } }
      format.turbo_stream
    end
  end

  def favorite
    current_user.favorites.find_or_create_by!(song: @song)
    flash[:notice] = "Added to favorites"
    redirect_to @song
  end

  def unfavorite
    current_user.favorites.find_by(song: @song)&.destroy
    flash[:notice] = "Removed from favorites"
    redirect_to @song
  end

  private

  def set_song
    @song = Song.find(params[:id])
  end

  def search_songs(query)
    cache_service.fetch("search:#{query.parameterize}", ttl: 10.minutes) do
      spotify_results = SpotifyService.new.search(query)
      spotify_results.map { |data| find_or_create_song(data) }
    end
  end

  def find_or_create_song(data)
    Song.find_or_create_by!(spotify_id: data[:spotify_id]) do |song|
      song.assign_attributes(data.except(:spotify_id, :popularity))
    end
  end

  def record_search(song)
    current_user.search_histories.create!(
      song: song,
      searched_at: Time.current
    )
  end

  def cached_explanation
    cache_service.fetch("explanation:#{@song.id}", ttl: 24.hours) do
      AiExplanationService.new.explain(@song)
    end
  end

  def cache_service
    @cache_service ||= CacheService.new
  end
end
