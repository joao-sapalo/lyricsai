FactoryBot.define do
  factory :song do
    sequence(:spotify_id) { |n| "spotify:track:#{n}" }
    title { "Test Song" }
    artist { "Test Artist" }
    album { "Test Album" }
    cover_url { "https://example.com/cover.jpg" }
    duration { rand(100_000..500_000) }
    release_year { rand(1990..2024) }
  end
end
