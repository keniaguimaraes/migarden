Rails.application.routes.draw do
  root 'dashboard#index'

  get 'dashboard/fertilize_all/new', to: 'dashboard#new_fertilize_all', as: :new_fertilize_all_dashboard
  post 'dashboard/fertilize_all', to: 'dashboard#fertilize_all', as: :fertilize_all_dashboard
  get 'dashboard/pest_control_all/new', to: 'dashboard#new_pest_control_all', as: :new_pest_control_all_dashboard
  post 'dashboard/pest_control_all', to: 'dashboard#pest_control_all', as: :pest_control_all_dashboard
  post 'dashboard/water_selected', to: 'dashboard#water_selected', as: :water_selected_dashboard
  get 'dashboard/fertilize_selected/new', to: 'dashboard#new_fertilize_selected', as: :new_fertilize_selected_dashboard
  post 'dashboard/fertilize_selected', to: 'dashboard#fertilize_selected', as: :fertilize_selected_dashboard
  get 'dashboard/pest_control_selected/new', to: 'dashboard#new_pest_control_selected', as: :new_pest_control_selected_dashboard
  post 'dashboard/pest_control_selected', to: 'dashboard#pest_control_selected', as: :pest_control_selected_dashboard

  resource :session, only: %i[new create destroy]
  resources :users, only: %i[new create]
  resource :settings, only: %i[show edit update] do
    post :test_telegram, on: :collection
    post :connect_telegram, on: :collection
    post :trigger_reminders, on: :collection
  end
  get '/calendar', to: 'calendar#index', as: :calendar
  get '/alertas', to: redirect('/calendar')

  resources :plants do
    member do
      patch :mark_as_watered
      get :fertilize_form
      get :pest_control_form
      patch :mark_as_fertilized
      patch :mark_as_pest_controlled
    end
  end
end
