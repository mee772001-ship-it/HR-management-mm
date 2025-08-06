class Salary < ApplicationRecord
  belongs_to :employee
validates :amount, presence: true, numericality: { greater_than: 0 }
validates :effective_date, presence: true
end
