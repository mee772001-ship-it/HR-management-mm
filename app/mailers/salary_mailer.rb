class SalaryMailer < ApplicationMailer
  def salary_updated
    @salary = params[:salary]
    @employee = @salary.employee
    mail(to: @employee.email, subject: "Salary Update Notification")
  end
end
