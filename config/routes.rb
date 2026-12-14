Rails.application.routes.draw do
  get "home/index"
  root "home#index"
  get "sales/kanri"
  
  get "customers/kensaku"
  get 'logout', to: 'customers#logout'
  get "reservations/mise"
  patch "reservations/:id/received", to: "reservations#received", as: :reservation_received
  devise_for :users
  get "reservations/top"
  get "reservations/lookup", to: "reservations#lookup", as: :reservation_lookup
  resources :reservations, only: [:new, :create]
  resources :product_masters
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  #root "product_masters#index"
end
