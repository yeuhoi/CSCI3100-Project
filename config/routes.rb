Rails.application.routes.draw do
  root "items#index"
  get "up", to: "rails/health#show"
  resource :session, only: [:new, :create, :destroy]
  resource :registration, only: [:new, :create]
  if Rails.env.test? || ENV["CUFIND_EMAIL_VERIFICATION_ENABLED"] == "true"
    resource :password_setup, only: [:show, :update]
    resource :email_verification, only: [:new, :create, :show, :update]
  else
    get "email_verification/new", to: redirect("/registration/new", status: 302)
  end
  resources :items, except: :destroy do
    resources :clues, only: :create
    member do
      patch :recover
      patch :receive
      patch :collect
      post :claim
      patch :review
    end
  end
  get "my-activity", to: "claims#index", as: :activity
end
