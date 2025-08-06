class SalaryReviewsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_employee, only: [ :index, :new, :create ]
  before_action :set_salary_review, only: [ :edit, :update, :destroy ]
  before_action :authorize_view!, only: [ :index ]
  before_action :authorize_edit!, only: [ :new, :create, :edit, :update, :destroy ]

 def index
  if params[:employee_id]
    @employee = Employee.find(params[:employee_id])
    @salary_reviews = @employee.salary_reviews.order(reviewed_date: :desc)
  else
    # Handle global listing
    if current_user.staff?
      @salary_reviews = SalaryReview.where(employee_id: current_user.employee&.id)
    elsif current_user.manager?
      @salary_reviews = SalaryReview.where(employee_id: Employee.where(manager_id: current_user.id).pluck(:id))
    else
      @salary_reviews = SalaryReview.all
    end
  end
end



  def my_reviews
    if current_user.employee
      @salary_reviews = SalaryReview.where(employee_id: current_user.employee.id).order(reviewed_date: :desc)
    else
      @salary_reviews = SalaryReview.none
      flash.now[:alert] = "You have no employee profile."
    end
    render :index
  end

  def new
    @salary_review = @employee.salary_reviews.new
  end

  def create
    @salary_review = @employee.salary_reviews.new(salary_review_params)
    if @salary_review.save
      redirect_to employee_salary_reviews_path(@employee), notice: "Salary review created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @salary_review.update(salary_review_params)
      redirect_to salary_reviews_path, notice: "Salary review updated successfully."
    else
      render :edit
    end
  end

  def destroy
    @salary_review.destroy
    redirect_to salary_reviews_path, notice: "Salary review deleted."
  end

  private

  def set_employee
    @employee = Employee.find_by(id: params[:employee_id])
  end

  def set_salary_review
    @salary_review = SalaryReview.find(params[:id])
  end

  def salary_review_params
    params.require(:salary_review).permit(:employee_id, :reviewed_date, :previous_salary, :new_salary, :increase_amount, :next_review_date)
  end

  def authorize_view!
    if @employee.present? && current_user != @employee.user && !current_user.admin? && !current_user.manager?
      redirect_to root_path, alert: "Access denied."
    end
  end

  def authorize_edit!
    unless current_user.admin? || current_user.manager?
      redirect_to root_path, alert: "Only managers or admins can manage salary reviews."
    end
  end
end
