FactoryBot.define do
  factory :lyric do
    song
    content { "Sample lyrics text" }
    language { "en" }
    synced { false }
  end
end
