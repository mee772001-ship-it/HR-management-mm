class User < ApplicationRecord
  enum :role, { staff: 0, manager: 1, admin: 2 }

  has_one :employee, dependent: :destroy
  has_many :leave_requests, through: :employee
  has_many :announcements, foreign_key: "created_by_id", dependent: :destroy

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  after_create :create_employee_profile

  def self.find_first_by_auth_conditions(warden_conditions)
    where(warden_conditions).first
  end

  private
def create_employee_profile
  return if employee.present?

  emp_name = email.split("@").first
  emp_email = email

  # Ensure unique employee email
  suffix = 1
  while Employee.exists?(email: emp_email)
    local, domain = email.split("@")
    emp_email = "#{local}_#{suffix}@#{domain}"
    suffix += 1
  end

  # Choose a manager only if one exists
  manager = User.manager.first # picks the first user with role 'manager'
  manager_id = manager&.id # if no manager found, will be nil

  emp = build_employee(
    name: emp_name,
    email: emp_email,
    nrc: generate_fake_nrc,
    primary_phone: generate_fake_phone,
    status: "working",
    manager_id: manager_id
  )

  unless emp.save
    Rails.logger.error("Failed to create employee for User #{id} (#{email}): #{emp.errors.full_messages.join(', ')}")
  end
end


  def generate_fake_nrc
    loop do
      fake = "#{rand(1..14)}/KaMa(N)#{rand(100000..999999)}"
      break fake unless Employee.exists?(nrc: fake)
    end
  end

  def generate_fake_phone
    loop do
      phone = "09#{rand(100000000..999999999)}"
      break phone unless Employee.exists?(primary_phone: phone)
    end
  end
end
