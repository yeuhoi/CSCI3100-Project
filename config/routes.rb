Rails.application.routes.draw do
  root "items#index"
  get "up", to: "rails/health#show"
  resource :session, only: [:new, :create, :destroy]
  resources :items, except: :destroy do
    member do
      patch :receive
      patch :collect
      post :claim
      patch :review
    end
  end
  get "my-activity", to: "claims#index", as: :activity
end
