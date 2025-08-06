class AddLeaveTypeToLeaveRequests < ActiveRecord::Migration[6.1]
  def change
    add_reference :leave_requests, :leave_type, foreign_key: true, null: true
  end
end
