class SalariesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_employee
  before_action :authorize_view!
  before_action :authorize_edit!, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_salary, only: [ :edit, :update, :destroy ]

  def index
    @salaries = @employee.salaries.order(effective_date: :desc)
  end
def show
  @salary = @employee.salaries.find(params[:id])
end

  def new
    @salary = @employee.salaries.new
  end

  def create
    @salary = @employee.salaries.new(salary_params)
    if @salary.save
      SalaryMailer.with(salary: @salary).salary_updated.deliver_later
      redirect_to employee_salaries_path(@employee), notice: "Salary added."
    else
      render :new
    end
  end

  def edit; end

  def update
    if @salary.update(salary_params)
      SalaryMailer.with(salary: @salary).salary_updated.deliver_later
      redirect_to employee_salaries_path(@employee), notice: "Salary updated."
    else
      render :edit
    end
  end

  def destroy
    @salary.destroy
    redirect_to employee_salaries_path(@employee), notice: "Salary deleted."
  end

  private

  def set_employee
    @employee = Employee.find(params[:employee_id])
  end

  def set_salary
    @salary = @employee.salaries.find(params[:id])
  end

  def salary_params
    params.require(:salary).permit(:amount, :effective_date, :notes)
  end

  def authorize_view!
    unless current_user.admin? || current_user.manager? || current_user == @employee.user
      redirect_to root_path, alert: "Not authorized to view salary records."
    end
  end

  def authorize_edit!
    unless current_user.admin? || current_user.manager?
      redirect_to root_path, alert: "Only managers or admins can modify salary records."
    end
  end
end
