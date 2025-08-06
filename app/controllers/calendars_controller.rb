class CalendarsController < ApplicationController
  before_action :authenticate_user!

  def index
    if current_user.admin? || current_user.manager?
      @leaves = LeaveRequest.where(status: "approved")
    else
      @leaves = current_user.leave_requests.where(status: "approved")
    end

    respond_to do |format|
      format.html
      format.json {
        events = @leaves.map do |leave|
         {
  id: leave.id,
  title: "#{leave.employee&.name || 'Employee'} Leave",
  start: leave.start_date.iso8601,
  end: (leave.end_date + 1.day).iso8601,
  color: "#ff0000",
  textColor: "#000000"
}
        end
        render json: events
      }
    end
  end
end
