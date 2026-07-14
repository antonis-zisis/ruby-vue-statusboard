Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    resource :overview, only: :show, controller: "overview"
  end

  # Built-in fake services the demo sources point at (see db/seeds.rb).
  scope :mock, controller: :mock do
    get "sites/:slug", action: :site
    get "apps/:slug/health", action: :app_health
    get "apps/:slug/internal/stats", action: :app_stats
  end
end
