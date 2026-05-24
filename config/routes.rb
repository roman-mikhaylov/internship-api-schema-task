Rails.application.routes.draw do
  resources :students, only: [:create, :destroy]

  resources :schools, only: [] do
    resources :school_classes, path: 'classes', only: [:index] do
      resources :students, only: [:index], module: :school_classes
    end
  end
end