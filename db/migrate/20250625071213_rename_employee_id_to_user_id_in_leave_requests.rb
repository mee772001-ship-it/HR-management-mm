class RenameEmployeeIdToUserIdInLeaveRequests < ActiveRecord::Migration[7.0]
  def change
    rename_column :leave_requests, :employee_id, :user_id
  end
end
