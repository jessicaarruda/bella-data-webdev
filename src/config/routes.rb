# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check
  get 'manifest' => 'rails/pwa#manifest', as: :pwa_manifest, defaults: { format: :json }
  get 'service-worker' => 'rails/pwa#service_worker', as: :pwa_service_worker, defaults: { format: :js }

  root 'home#index'
end
