FactoryBot.define do
  factory :recommendation do
    user
    song
    score { rand(0.0..1.0) }
  end
end
