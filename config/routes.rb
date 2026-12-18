Rails.application.routes.draw do
  devise_for :users
  root to: "pages#home"

  resources :challenges, only: [:index, :show, :new, :create, :edit, :update] do
    post :review, on: :member
    post :generate_next, on: :member
  end
  resources :assessments, only: [:new, :create, :show]

  resources :challenges, only: [] do
    resources :chats, only: [:create]
  end

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
  get "perfil", to: "profiles#show", as: :profile
end
