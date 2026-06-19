class RecommendationService
  def initialize(user)
    @user = user
  end

  def generate!
    return [] unless @user

    songs_by_genre = fetch_songs_by_user_genre_preferences
    return fallback_recommendations if songs_by_genre.blank?

    recommendations = songs_by_genre.map do |song|
      score = calculate_score(song)
      { song: song, score: score }
    end

    recommendations.sort_by { |r| -r[:score] }.first(20)
  end

  def personalized(limit: 10)
    @user.recommendations.by_score.top(limit).includes(:song)
  end

  def popular(limit: 10)
    Song.popular.limit(limit)
  end

  private

  def fetch_songs_by_user_genre_preferences
    favorite_artists = @user.favorite_songs.pluck(:artist).uniq
    return [] if favorite_artists.blank?

    Song.where.not(id: @user.favorite_songs.pluck(:id))
        .where(artist: favorite_artists)
        .limit(50)
  end

  def calculate_score(song)
    score = 0.0

    score += 0.3 if song.release_year && song.release_year >= 2020

    favorite_count = song.favorites.count
    score += [ favorite_count * 0.05, 0.3 ].min

    if @user.search_histories.joins(:song).exists?(songs: { artist: song.artist })
      score += 0.2
    end

    if @user.favorite_songs.where(artist: song.artist).exists?
      score += 0.2
    end

    [ score, 1.0 ].min
  end

  def fallback_recommendations
    Song.popular.limit(10)
  end
end
