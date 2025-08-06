class LeaveRequestsController < ApplicationController
  skip_before_action :authorize_dashboard_access, only: [ :create, :new ]

  before_action :authenticate_user!
  before_action :set_leave_request, only: %i[show edit update destroy approve reject]
  before_action :authorize_manager!, only: %i[approve reject]
  before_action :authorize_edit!, only: %i[edit update destroy]
  before_action :set_leave_types, only: %i[index new create]

  def index
    if current_user.admin?
      @leave_requests = LeaveRequest.includes(employee: :user).order(created_at: :desc)
    elsif current_user.manager?
      @leave_requests = LeaveRequest.joins(:employee)
                                    .where(employees: { manager_id: current_user.id })
                                    .includes(employee: :user)
                                    .order(created_at: :desc)
    else
      @leave_requests = current_user.leave_requests.order(created_at: :desc)
    end

    if current_user.employee.present?
      @leave_request = current_user.employee.leave_requests.new
    end
  end

  def new
    if current_user.employee.present?
      @leave_request = current_user.employee.leave_requests.new
    else
      redirect_to roles_path, alert: "You must have an employee profile to create leave requests."
    end
  end

  def create
  employee = current_user.employee
  unless employee
    redirect_to staff_dashboard_path, alert: "You must have an employee profile."
    return
  end

  leave_type = LeaveType.find_by(id: leave_request_params[:leave_type_id])
  unless leave_type
    redirect_to leave_requests_path, alert: "Invalid leave type."
    return
  end

  # Ensure manager_id is valid or nil
  manager_id = employee.manager_id
  manager_id = nil unless User.exists?(manager_id)

  @leave_request = employee.leave_requests.new(
    leave_type: leave_type,
    start_date: leave_request_params[:start_date],
    end_date: leave_request_params[:end_date],
    reason: leave_request_params[:reason],
    manager_id: manager_id,
    status: "pending"
  )

  if @leave_request.save
    redirect_to leave_requests_path, notice: "Leave request submitted successfully!"
  else
    @leave_requests = current_user.leave_requests.order(created_at: :desc)
    render :index, status: :unprocessable_entity
  end
end

  def show
    authorize_view!
  end

  def edit; end

  def update
    if @leave_request.update(leave_request_params)
      redirect_to leave_requests_path, notice: "Leave request updated."
    else
      render :edit
    end
  end

  def destroy
    @leave_request.destroy
    redirect_to leave_requests_path, notice: "Leave request deleted."
  end

  def approve
    if @leave_request.pending?
      @leave_request.update(status: "approved")
      redirect_to leave_requests_path, notice: "Leave request approved."
    else
      redirect_to leave_requests_path, alert: "Cannot approve this request."
    end
  end

  def reject
    if @leave_request.pending?
      @leave_request.update(status: "rejected")
      redirect_to leave_requests_path, notice: "Leave request rejected."
    else
      redirect_to leave_requests_path, alert: "Cannot reject this request."
    end
  end

  private

  def set_leave_request
    @leave_request = LeaveRequest.find(params[:id])
  end

  def leave_request_params
    params.require(:leave_request).permit(:start_date, :end_date, :reason, :leave_type_id, documents: [])
  end

  def set_leave_types
    @leave_types = LeaveType.all
  end

  # Authorization helpers

  def authorize_view!
    return if current_user.admin?
    return if @leave_request.employee.user == current_user

    if current_user.manager?
      unless @leave_request.employee.manager_id == current_user.id
        redirect_to leave_requests_path, alert: "You are not authorized to view this request."
      end
    else
      redirect_to leave_requests_path, alert: "Not authorized."
    end
  end

  def authorize_edit!
    unless current_user.admin? || current_user.manager? || @leave_request.employee.user == current_user
      redirect_to leave_requests_path, alert: "You can only edit your own request."
    end
  end

  def authorize_manager!
    return if current_user.admin?

    if current_user.manager?
      unless @leave_request.employee.manager_id == current_user.id
        redirect_to leave_requests_path, alert: "You are not authorized to approve/reject this leave request."
      end
    else
      redirect_to leave_requests_path, alert: "Only managers and admins can do this."
    end
  end
end
