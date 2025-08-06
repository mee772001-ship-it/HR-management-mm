class LeaveQuota < ApplicationRecord
  belongs_to :employee
  belongs_to :leave_type

  validates :year, presence: true
  validates :quota, :used, presence: true, numericality: { greater_than_or_equal_to: 0 }

  def remaining
    quota - used
  end
end
