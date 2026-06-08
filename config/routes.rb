Rails.application.routes.draw do
  mount MissionControl::Jobs::Engine, at: "/jobs"

  root "products#index"

  resources :products, only: %i[index show] do
    resources :reviews, only: %i[create destroy]
    resource :review_summaries, only: :create, controller: "product_review_summaries"
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
