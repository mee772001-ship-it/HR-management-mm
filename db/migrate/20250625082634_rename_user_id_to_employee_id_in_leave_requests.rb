class RenameUserIdToEmployeeIdInLeaveRequests < ActiveRecord::Migration[7.0]
  def change
    rename_column :leave_requests, :user_id, :employee_id
  end
end
