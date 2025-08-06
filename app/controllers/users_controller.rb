class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin_or_manager!

  def index
    @users = User.order(created_at: :desc)
  end

  def new
    @user = User.new
  end

 def create
  @user = User.new(user_params)
  Rails.logger.info "UsersController#create called with params: #{user_params.inspect}"
  if @user.save
    redirect_to users_path, notice: "User created successfully."
  else
    Rails.logger.info "User save failed: #{@user.errors.full_messages.join(', ')}"
    render :new, status: :unprocessable_entity
  end
end


  def edit
    @user = User.find(params[:id])
  end

  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      redirect_to users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user = User.find(params[:id])
    @user.destroy
    redirect_to users_path, notice: "User deleted."
  end

  private

  def user_params
    params.require(:user).permit(:email, :role, :password, :password_confirmation)
  end

  def authorize_admin_or_manager!
    unless current_user.admin? || current_user.manager?
      redirect_to authenticated_root_path, alert: "Not authorized."
    end
  end
end
