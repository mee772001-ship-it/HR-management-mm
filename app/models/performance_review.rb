class PerformanceReview < ApplicationRecord
  belongs_to :employee
  belongs_to :reviewer, class_name: "User"

  validates :review_date, presence: true
  validates :comments, presence: true
  validates :score,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 10
            },
            allow_nil: true
end
