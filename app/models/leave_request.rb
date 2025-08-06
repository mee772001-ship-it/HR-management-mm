class LeaveRequest < ApplicationRecord
  belongs_to :employee
  belongs_to :leave_type
  belongs_to :manager, class_name: "User", optional: true

 has_many_attached :documents
  enum :status, { pending: "pending", approved: "approved", rejected: "rejected" }

  validates :start_date, :end_date, :leave_type, presence: true
  validate :end_date_after_start_date
  validate :enough_leave_quota, on: :create

  before_validation :set_default_status, on: :create

  private

  def set_default_status
    self.status ||= "pending"
  end

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    if end_date < start_date
      errors.add(:end_date, "must be after start date")
    end
  end

  def enough_leave_quota
    return unless employee && leave_type && start_date && end_date

    requested_days = (end_date - start_date).to_i + 1
    current_year = start_date.year

    quota = employee.leave_quotas.find_by(leave_type: leave_type, year: current_year)
    if quota.nil?
      errors.add(:base, "No leave quota found for #{leave_type.name} in #{current_year}")
      return
    end

    if requested_days > quota.remaining
      errors.add(:base, "Insufficient leave quota. You have #{quota.remaining} days remaining for #{leave_type.name}.")
    end
  end
end
