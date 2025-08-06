class AnnouncementsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_announcement, only: %i[show edit update destroy]

  def index
    @announcements = Announcement.order(created_at: :desc)
  end

 def show
  # @announcement is already set by set_announcement
end

  def new
    @announcement = Announcement.new
  end

  def create
    @announcement = Announcement.new(announcement_params)
    @announcement.created_by_id = current_user.id
    if @announcement.save
      redirect_to announcements_path, notice: "Announcement created."
    else
      render :new
    end
  end

  def edit; end

  def update
    if @announcement.update(announcement_params)
      redirect_to announcements_path, notice: "Announcement updated."
    else
      render :edit
    end
  end

  def destroy
    @announcement.destroy
    redirect_to announcements_path, notice: "Announcement deleted."
  end

  private

  def set_announcement
    @announcement = Announcement.find(params[:id])
  end

  def announcement_params
    params.require(:announcement).permit(:title, :content)
  end

  def authorize_admin_or_manager!
    redirect_to roles_path, alert: "Access denied." unless current_user.admin? || current_user.manager?
  end
end
