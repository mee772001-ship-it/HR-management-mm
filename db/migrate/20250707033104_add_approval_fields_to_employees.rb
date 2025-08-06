class AddApprovalFieldsToEmployees < ActiveRecord::Migration[7.0]
  def change
    add_column :employees, :approved, :boolean, default: false, null: false
    add_column :employees, :approved_at, :datetime
    add_column :employees, :approved_by_id, :integer
    add_index :employees, :approved_by_id
  end
end
