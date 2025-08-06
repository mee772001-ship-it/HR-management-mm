class AssignmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin_or_manager, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_assignment, only: [ :edit, :update, :destroy ]

  def new
    @assignment = Assignment.new
    @employees = Employee.all
    @projects = Project.all
  end

  def create
    @assignment = Assignment.new(assignment_params)

    if @assignment.save
      redirect_to employee_path(@assignment.employee), notice: "Project assigned successfully."
    else
      @employees = Employee.all
      @projects = Project.all
      flash.now[:alert] = @assignment.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @employees = Employee.all
    @projects = Project.all
  end

  def update
    if @assignment.update(assignment_params)
      redirect_to employee_path(@assignment.employee), notice: "Assignment updated successfully."
    else
      @employees = Employee.all
      @projects = Project.all
      flash.now[:alert] = @assignment.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    employee = @assignment.employee
    @assignment.destroy
    redirect_to employee_path(employee), notice: "Assignment removed."
  end

  private

  def set_assignment
    @assignment = Assignment.find(params[:id])
  end

  def assignment_params
    params.require(:assignment).permit(:employee_id, :project_id, :role, :assigned_on)
  end

  def authorize_admin_or_manager
    unless current_user&.role.in?(%w[admin manager])
      redirect_to root_path, alert: "Access denied."
    end
  end
end
