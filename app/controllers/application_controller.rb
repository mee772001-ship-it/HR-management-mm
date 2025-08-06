class ApplicationController < ActionController::Base
 before_action :authorize_dashboard_access

private

def authorize_dashboard_access
  if controller_name.in?(%w[users leave_requests]) && action_name.in?(%w[new create edit update destroy])
    unless current_user.admin? || current_user.manager?
      redirect_to admin_dashboard_path, alert: "You do not have permission to perform this action."
    end
  end
end # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
   def after_reset_password_path_for(resource)
    new_user_session_path
  end
end
