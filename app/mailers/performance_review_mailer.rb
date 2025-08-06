class PerformanceReviewMailer < ApplicationMailer
  def review_updated
    @review = params[:review]
    @employee = @review.employee
    mail(to: @employee.email, subject: "Performance Review Notification")
  end
end
