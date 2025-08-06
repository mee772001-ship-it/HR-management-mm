class AddManagerIdToLeaveRequests < ActiveRecord::Migration[8.0]
  def change
    add_column :leave_requests, :manager_id, :integer
  end
end
