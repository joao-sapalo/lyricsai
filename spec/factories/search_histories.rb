FactoryBot.define do
  factory :search_history do
    user
    song
    searched_at { Time.current }
  end
end
