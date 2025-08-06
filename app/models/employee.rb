class Employee < ApplicationRecord
  attr_accessor :skip_staff_validations

  enum :status, { working: 0, resigned: 1, fired: 2 }

  belongs_to :user
  belongs_to :manager, class_name: "User", optional: true

  has_many :salaries, dependent: :destroy
  has_many :performance_reviews, dependent: :destroy
  has_many :leave_quotas, dependent: :destroy
  has_many :leave_types, through: :leave_quotas

  has_many :leave_requests, dependent: :destroy
  has_many :salary_reviews, dependent: :destroy

  has_many :assignments, dependent: :destroy
  has_many :projects, through: :assignments

  has_many_attached :documents

  validates :name, presence: true

  validates :email, presence: true, uniqueness: { case_sensitive: false }, unless: :skip_staff_validations

  validates :nrc, uniqueness: true, format: {
    with: /\A\d{1,2}\/[a-zA-Z]{3,7}\(N\)\d{6}\z/,
    message: "must be in NRC format like 12/PaKa(N)123456"
  }, unless: :skip_staff_validations

  validates :primary_phone, uniqueness: true, format: {
    with: /\A09\d{7,9}\z/,
    message: "must start with 09 and be 9 to 11 digits"
  }, unless: :skip_staff_validations

  validates :secondary_phone, allow_blank: true, format: {
    with: /\A09\d{7,9}\z/,
    message: "must start with 09 and be 9 to 11 digits"
  }, unless: :skip_staff_validations

  after_create :assign_default_quotas

  def assign_leave_quotas(year = Date.current.year)
    LeaveType.find_each do |lt|
      leave_quotas.find_or_create_by!(leave_type: lt, year: year) do |quota|
        quota.quota = lt.default_quota
        quota.used = 0
      end
    end
  end

  def full_name
    name
  end

  private

  def assign_default_quotas
    LeaveType.find_each do |leave_type|
      leave_quotas.create!(
        leave_type: leave_type,
        year: Date.today.year,
        quota: leave_type.default_quota,
        used: 0
      )
    end
  end
end
