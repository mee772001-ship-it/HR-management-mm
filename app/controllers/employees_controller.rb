class EmployeesController < ApplicationController
  before_action :authenticate_user!

  # Allow staff to view index and show; only admin/manager can create/edit/delete
  before_action :authorize_view!, only: [ :index, :show ]
  before_action :authorize_admin_or_manager!, except: [ :index, :show, :edit_own_profile, :update_own_profile, :my_reviews ]
  before_action :set_employee, only: %i[show edit update destroy]
  before_action :authorize_edit!, only: %i[new create edit update destroy]

  def index
    search_term = params[:search].present? ? "%#{params[:search].downcase}%" : nil

    if current_user.admin?
      @employees = if search_term
                     Employee.where("LOWER(name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(position) LIKE ?", search_term, search_term, search_term).order(:name)
      else
                     Employee.order(:name)
      end
    elsif current_user.manager?
      if search_term
        @employees = Employee.where(manager_id: current_user.id)
                             .where("LOWER(name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(position) LIKE ?", search_term, search_term, search_term)
                             .order(:name)
      else
        @employees = Employee.where(manager_id: current_user.id).order(:name)
      end
    elsif current_user.staff?
      if search_term
        @employees = Employee.select(:id, :name, :email, :position, :primary_phone, :secondary_phone, :status)
                             .where("LOWER(name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(position) LIKE ?", search_term, search_term, search_term)
                             .order(:name)
      else
        @employees = Employee.select(:id, :name, :email, :position, :primary_phone, :secondary_phone, :status).order(:name)
      end
    else
      @employees = Employee.none
    end

    # Status counts for admin/manager only
    employees_scope = if current_user.admin?
                        Employee.all
    elsif current_user.manager?
                        Employee.where(manager_id: current_user.id)
    else
                        Employee.none
    end

    active_statuses = [ "active", "working" ]
    @status_counts = {
      active: employees_scope.where(status: active_statuses).count,
      resigned: employees_scope.where(status: "resigned").count,
      fired: employees_scope.where(status: "fired").count
    }
  end

  def show
    @employee = Employee.find(params[:id])
    @assigned_projects = @employee.assignments.includes(:project)
  end

  def new
    @employee = Employee.new
  end

  def create
  @employee = Employee.new(employee_params)
  @employee.manager_id = current_user.id if current_user.manager?

  if current_user.admin? && @employee.email.blank?
    @employee.email = "admin_added_#{SecureRandom.hex(5)}@example.com"
    @employee.skip_staff_validations = true
  end

  if @employee.save
    redirect_to @employee, notice: "Employee created successfully."
  else
    flash.now[:alert] = @employee.errors.full_messages.to_sentence
    render :new, status: :unprocessable_entity
  end
end


  def edit; end

  def update
    @employee.skip_staff_validations = true if current_user.admin?

    if current_user.manager?
      filtered_params = employee_params.except(:manager_id)
      if @employee.update(filtered_params)
        redirect_to @employee, notice: "Employee updated."
      else
        render :edit, status: :unprocessable_entity
      end
    else
      if @employee.update(employee_params)
        redirect_to @employee, notice: "Employee updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end
  end

  def destroy
    @employee.destroy
    redirect_to employees_path, notice: "Employee deleted successfully."
  end

  # ... rest of your controller code (my_team, edit_own_profile, update_own_profile, my_reviews, private methods) remain unchanged



  def my_team
    unless current_user.manager?
      redirect_to root_path, alert: "Only managers can view their team."
      return
    end

    @employees = Employee.where(manager_id: current_user.id).order(:name)
  end

  def edit_own_profile
    @employee = current_user.employee
    unless @employee
      redirect_to staff_dashboard_path, alert: "You do not have an assigned employee profile yet."
    end
  end

  def update_own_profile
    @employee = current_user.employee
    if @employee.update(own_profile_params)
      redirect_to staff_dashboard_path, notice: "Your employee profile was updated successfully."
    else
      flash.now[:alert] = "Failed to update your profile."
      render :edit_own_profile, status: :unprocessable_entity
    end
  end

  def my_reviews
    unless current_user.staff?
      redirect_to root_path, alert: "Only staff can access this page."
      return
    end

    @employee = current_user.employee
    if @employee.nil?
      redirect_to root_path, alert: "Your employee profile is missing."
      return
    end

    @performance_reviews = @employee.performance_reviews.order(created_at: :desc)
    @salary_reviews = @employee.salary_reviews.order(created_at: :desc)
  end

  private

  def set_employee
    @employee = Employee.find(params[:id])
  end

  def employee_params
    permitted = [
      :user_id, :name, :email, :nrc, :primary_phone, :secondary_phone,
      :date_of_birth, :permenant_address, :current_address, :department,
      :position, :joined_date, :probation_end_date, :left_date,
      :probation_salary, :current_salary, :status, :notes, documents: []
    ]
    permitted << :manager_id if current_user.admin?
    params.require(:employee).permit(permitted)
  end

  def own_profile_params
    params.require(:employee).permit(
      :name,
      :department,
      :position,             # If you ever want this editable later
      :primary_phone,
      :secondary_phone,
      :nrc,
      :date_of_birth,
      :permenant_address,
      :current_address
    )
  end

  # Only admins or managers can create/edit/delete
  def authorize_admin_or_manager!
    unless current_user.admin? || current_user.manager?
      redirect_to roles_path, alert: "Not authorized."
    end
  end

  # Allow staff, manager, admin to view index and show
  def authorize_view!
    unless current_user.admin? || current_user.manager? || current_user.staff?
      redirect_to root_path, alert: "Not authorized."
    end
  end

  # Only admin can create, admin and manager can edit/update/delete
  def authorize_edit!
    if [ "new", "create" ].include?(action_name) && !current_user.admin?
      redirect_to employees_path, alert: "Only admins can create new employees."
    elsif !current_user.admin? && !current_user.manager?
      redirect_to employees_path, alert: "You are not authorized to modify employees."
    end
  end
end
