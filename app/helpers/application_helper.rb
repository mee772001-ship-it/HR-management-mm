module ApplicationHelper
  def admin_or_manager?
    current_user && (current_user.admin? || current_user.manager?)
  end
end
