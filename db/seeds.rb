# db/seeds.rb

puts "Seeding users..."

admin = User.find_or_create_by!(email: "yadanar2882002@gmail.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.role = :admin
end

manager = User.find_or_create_by!(email: "lynnyadanar66@gmail.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.role = :manager
end

staff = User.find_or_create_by!(email: "test@gmail.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.role = :staff
end

puts "Seeding employees..."

[ admin, manager, staff ].each do |user|
  Employee.find_or_create_by!(user: user) do |emp|
    emp.name = user.email.split('@').first.titleize
    emp.position = user.role.to_s.titleize
    emp.department = "General"
    emp.email = user.email
    emp.manager = (user == staff ? manager : nil)
    emp.nrc = emp.nrc.presence || "12/PaKa(N)123456"
    emp.primary_phone = emp.primary_phone.presence || "09123456789"
    emp.date_of_birth = emp.date_of_birth.presence || 30.years.ago.to_date
    emp.permenant_address = emp.permenant_address.presence || "123 Main St"
    emp.current_address = emp.current_address.presence || "456 Secondary St"
  end
end

puts "Seeding leave types..."

annual_leave = LeaveType.find_or_create_by!(name: "Annual Leave") do |lt|
  lt.default_quota = 14
  lt.carry_forward_allowed = true
end

sick_leave = LeaveType.find_or_create_by!(name: "Sick Leave") do |lt|
  lt.default_quota = 10
  lt.carry_forward_allowed = false
end

maternity_leave = LeaveType.find_or_create_by!(name: "Maternity Leave") do |lt|
  lt.default_quota = 90
  lt.carry_forward_allowed = false
end

leave_types = [ annual_leave, sick_leave, maternity_leave ]

puts "Seeding leave quotas..."

Employee.find_each do |employee|
  leave_types.each do |lt|
    LeaveQuota.find_or_create_by!(
      employee: employee,
      leave_type: lt,
      year: Date.today.year
    ) do |q|
      q.quota = lt.default_quota
      q.used = 0
    end
  end
end

puts "Seeding leave request for staff..."

staff_employee = Employee.find_by(user: staff)

LeaveRequest.find_or_create_by!(
  employee: staff_employee,
  leave_type: annual_leave,
  start_date: Date.today + 2,
  end_date: Date.today + 5
) do |lr|
  lr.reason = "Test approved leave"
  lr.status = :approved
end

puts "✅ Seed data loaded successfully!"
