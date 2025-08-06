class PerformanceReviewsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_employee, except: [ :index, :my_reviews ]
  before_action :set_review, only: [ :edit, :update, :destroy ]
  before_action :authorize_view!
  before_action :authorize_edit!, only: [ :new, :create, :edit, :update, :destroy ]

 def index
  if params[:employee_id]
    @employee = Employee.find(params[:employee_id])
    @performance_reviews = @employee.performance_reviews.order(review_date: :desc)
  else
    # your existing logic (for all reviews)
    if current_user.staff?
      @performance_reviews = PerformanceReview.where(employee_id: current_user.employee&.id)
    elsif current_user.manager?
      @performance_reviews = PerformanceReview.where(employee_id: Employee.where(manager_id: current_user.id).pluck(:id))
    else
      @performance_reviews = PerformanceReview.all
    end
  end
end



def show
  @review = @employee.performance_reviews.find(params[:id])
  # Optional: render default show view (app/views/performance_reviews/show.html.erb)
end

  def my_reviews
    if current_user.employee
      @performance_reviews = PerformanceReview.where(employee_id: current_user.employee.id).order(review_date: :desc)
    else
      @performance_reviews = PerformanceReview.none
      flash.now[:alert] = "You have no employee profile."
    end
    render :index  # reuse index view
  end

  def new
    @review = @employee.performance_reviews.new
  end

  def create
    @review = @employee.performance_reviews.new(review_params)
    @review.reviewer = current_user
    if @review.save
      PerformanceReviewMailer.with(review: @review).review_updated.deliver_later
      redirect_to employee_performance_reviews_path(@employee), notice: "Review created."
    else
      render :new
    end
  end

  def edit; end

  def update
    if @review.update(review_params)
      PerformanceReviewMailer.with(review: @review).review_updated.deliver_later
      redirect_to employee_performance_reviews_path(@employee), notice: "Review updated."
    else
      render :edit
    end
  end

  def destroy
    @review.destroy
    redirect_to employee_performance_reviews_path(@employee), notice: "Review deleted."
  end

  private

  def set_employee
    @employee = Employee.find(params[:employee_id])
  end

  def set_review
    @review = @employee.performance_reviews.find(params[:id])
  end

  def review_params
    params.require(:performance_review).permit(:review_date, :comments, :score, :category)
  end

  def authorize_view!
    # Allow viewing all if @employee is nil (e.g. index)
    return if @employee.nil?

    unless current_user.admin? || current_user.manager? || current_user == @employee.user
      redirect_to root_path, alert: "Not authorized to view reviews."
    end
  end

  def authorize_edit!
    unless current_user.admin? || current_user.manager?
      redirect_to root_path, alert: "Only managers or admins can manage reviews."
    end
  end
end
