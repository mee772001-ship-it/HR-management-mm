class LeaveTypesController < ApplicationController
  before_action :set_leave_type, only: [ :show, :edit, :update, :destroy ]

  def index
    @leave_types = LeaveType.all
  end

  def new
    @leave_type = LeaveType.new
  end

  def create
    @leave_type = LeaveType.new(leave_type_params)
    if @leave_type.save
      redirect_to leave_types_path, notice: "Leave type created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @leave_type.update(leave_type_params)
      redirect_to leave_types_path, notice: "Leave type updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @leave_type.destroy
    redirect_to leave_types_path, notice: "Leave type deleted successfully."
  end

  private

  def set_leave_type
    @leave_type = LeaveType.find(params[:id])
  end

  def leave_type_params
    params.require(:leave_type).permit(:name)
  end
end
