Rails.application.routes.draw do
  root 'static_pages#home'

  get    '/signup', to: 'users#new'
  get    '/login',  to: 'sessions#new'
  post   '/login',  to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'

  resources :users, except: [:new]

  resources :rooms, only: [:index, :new, :create, :show] do
    resources :messages, only: [:create]
  end

  # Direct messages: /inbox lists conversations, /dm/:user_id is a thread with one person
  get  '/inbox',       to: 'private_messages#index', as: :inbox
  get  '/dm/:user_id', to: 'private_messages#show',  as: :conversation
  post '/dm/:user_id', to: 'private_messages#create'
end
