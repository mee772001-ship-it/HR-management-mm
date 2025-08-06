class DashboardsController < ApplicationController
  before_action :authenticate_user!
  layout "dashboard"

  # Example: add this if you want to restrict some actions to admin or manager only
  # before_action :authorize_admin_or_manager!, only: [:admin, :manager]

  def redirect_by_role
    case current_user.role
    when "admin"
      redirect_to admin_dashboard_path
    when "manager"
      redirect_to manager_dashboard_path
    else
      redirect_to staff_dashboard_path
    end
  end

  def admin
    authorize_admin!
    # Admin dashboard logic here
  end

  def manager
    authorize_manager!

    # Employees assigned to the current manager
    @team_members = Employee.includes(:user).where(manager_id: current_user.id)

    # Pending leave requests from team members
    @pending_requests = LeaveRequest.where(employee_id: @team_members.pluck(:id), status: "pending")
  end

  def staff
    if current_user.employee
      @employee = current_user.employee
      @leave_request = LeaveRequest.new
      @leave_types = LeaveType.all
      @leave_requests = @employee.leave_requests.includes(:leave_type).order(created_at: :desc)

      # Fetch only the current user's own reviews
      @performance_reviews = @employee.performance_reviews.order(created_at: :desc)
      @salary_reviews = @employee.salary_reviews.order(created_at: :desc)
    else
      @leave_request = nil
      @leave_types = []
      @leave_requests = []
      @performance_reviews = []
      @salary_reviews = []
      flash.now[:alert] = "You need to complete your employee profile to view reviews."
    end
  end

  def test_leave_request_form
    @leave_request = LeaveRequest.new
  end

  def update_employee
    @employee = current_user.employee

    if @employee.update(staff_employee_params)
      redirect_to staff_dashboard_path, notice: "Your employee info was updated successfully."
    else
      # Reload data to re-render the staff dashboard with error messages
      @leave_request = LeaveRequest.new
      @leave_types = LeaveType.all
      @leave_requests = @employee.leave_requests.includes(:leave_type).order(created_at: :desc)
      @performance_reviews = @employee.performance_reviews.order(created_at: :desc)
      @salary_reviews = @employee.salary_reviews.order(created_at: :desc)

      flash.now[:alert] = "Failed to update your profile."
      render :staff, status: :unprocessable_entity
    end
  end

  private

 def staff_employee_params
  params.require(:employee).permit(
    :name,
    :primary_phone,
    :department,
    :nrc,
    :date_of_birth,
    :permenant_address,
    :current_address
  )
end



  def authorize_admin!
    unless current_user&.admin?
      redirect_to authenticated_root_path, alert: "Not authorized"
    end
  end

  def authorize_manager!
    unless current_user&.manager?
      redirect_to authenticated_root_path, alert: "Not authorized"
    end
  end

  def authorize_staff!
    unless current_user&.staff?
      redirect_to authenticated_root_path, alert: "Not authorized"
    end
  end

  def authorize_admin_or_manager!
    unless current_user.admin? || current_user.manager?
      redirect_to roles_path, alert: "Not authorized"
    end
  end
end
