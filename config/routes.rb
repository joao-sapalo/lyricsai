Rails.application.routes.draw do
  devise_for :users

  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  get "dashboard", to: "dashboard#index"

  resources :songs, only: %i[index show] do
    member do
      post :favorite
      delete :unfavorite
      get :lyrics
    end
    collection do
      get :search
    end
  end

  resources :favorites, only: %i[index destroy]

  resources :playlists do
    member do
      post :add_song
      delete :remove_song
    end
  end
end
