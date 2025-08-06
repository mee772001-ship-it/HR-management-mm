class LeaveType < ApplicationRecord
  validates :name, presence: true, uniqueness: true

has_many :leave_requests
  has_many :leave_quotas, dependent: :destroy
  has_many :employees, through: :leave_quotas
end
