class SalaryReview < ApplicationRecord
  belongs_to :employee

  validates :reviewed_date, presence: true
  # add other validations as needed
end
