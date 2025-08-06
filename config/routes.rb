Rails.application.routes.draw do
  get "leave_types/index"
  get "leave_types/show"
  get "leave_types/new"
  get "leave_types/edit"
  get "leave_types/create"
  get "leave_types/update"
  get "leave_types/destroy"
  # Devise user authentication with registrations disabled
  devise_for :users, skip: [ :registrations ]

  # Root routes
  unauthenticated do
    root to: redirect("/users/sign_in"), as: :unauthenticated_root
  end

  authenticated :user do
    root to: "dashboards#redirect_by_role", as: :authenticated_root
  end

  # Dashboard routes
  get "admin_dashboard", to: "dashboards#admin"
  get "manager_dashboard", to: "dashboards#manager"
  get "staff_dashboard", to: "dashboards#staff"
  patch "dashboard/staff/update_employee", to: "dashboards#update_employee", as: :staff_update_employee

  # Employees and nested resources
  resources :employees do
    resources :salaries
    resources :performance_reviews, except: [ :show ]
    resources :salary_reviews, except: [ :show ]
  end

  # Global review index routes
  resources :salary_reviews, only: [ :index ]
  resources :performance_reviews, only: [ :index ]

  # Leave requests with approval/rejection
  resources :leave_requests do
    member do
      patch :approve
      patch :reject
    end
  end

  # User and role management
  resources :users, only: [ :index, :new, :create, :edit, :update, :destroy ]
  resources :roles, only: [ :index, :new, :create, :edit, :update, :destroy ]

  # Assignments
  resources :assignments, only: [ :new, :create, :edit, :update, :destroy ]

  # Announcements
  resources :announcements
resources :projects
resources :leave_types

  # Custom employee/member views
  get "my_team", to: "employees#my_team", as: "my_team"
  get "my_reviews", to: "employees#my_reviews", as: "my_reviews"
  get "my_performance_reviews", to: "performance_reviews#my_reviews", as: :my_performance_reviews
  get "my_salary_reviews", to: "salary_reviews#my_reviews", as: :my_salary_reviews

  # My profile
  get "my_profile", to: "employees#profile", as: :my_profile
  get "/employee_profile/edit", to: "employees#edit_own_profile", as: :edit_own_employee_profile
  patch "/employee_profile", to: "employees#update_own_profile", as: :update_own_employee_profile

  # Calendar
  get "calendars", to: "calendars#index"

  # Test route (optional)
  get "test_leave_request_form", to: "dashboards#test_leave_request_form"

  # Home fallback
  get "home/index"
end
