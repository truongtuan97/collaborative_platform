Rails.application.routes.draw do
  namespace :api do
    # Health check
    get "health", to: "health#check"

    # Sessions (Login/Logout)
    resources :sessions, only: [ :create, :destroy ]

    # Users (Registration, Profile)
    resources :users, only: [ :create, :show, :update ] do
      collection do
        get :current
      end
    end

    # Organizations with nested resources
    resources :organizations, only: [ :index, :create, :show, :update, :destroy ] do
      resources :workspaces, only: [ :index, :create ]
    end

    # Workspaces and nested projects
    resources :workspaces, only: [ :show, :update, :destroy ] do
      resources :projects, only: [ :index, :create ]
    end

    # Projects and nested tasks
    resources :projects, only: [ :show, :update, :destroy ] do
      resources :tasks, only: [ :index, :create ]
    end

    # Tasks and related resources
    resources :tasks, only: [ :show, :update, :destroy ] do
      resources :comments, only: [ :index, :create ]
      resources :assignments, only: [ :index, :create, :destroy ]
    end

    # Comments
    resources :comments, only: [ :update, :destroy ]

    # Activity logs
    resources :activity_logs, only: [ :index ] do
      collection do
        get :for_task
      end
    end
  end

  # root "api/health#check"
end
