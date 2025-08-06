class ChangeStatusToIntegerInEmployees < ActiveRecord::Migration[7.1]
  def up
    # Add a temporary column to store enum-compatible values
    add_column :employees, :status_temp, :integer, default: 0

    # Migrate data: "working" => 0, "resigned" => 1
    Employee.reset_column_information
    Employee.find_each do |e|
      new_status = case e.status
      when "working" then 0
      when "resigned" then 1
      else 0
      end
      e.update_column(:status_temp, new_status)
    end

    # Remove old string column and rename the new one
    remove_column :employees, :status
    rename_column :employees, :status_temp, :status
  end

  def down
    # Optional rollback logic
    add_column :employees, :status_old, :string
    Employee.reset_column_information
    Employee.find_each do |e|
      old_status = case e.status
      when 0 then "working"
      when 1 then "resigned"
      else "working"
      end
      e.update_column(:status_old, old_status)
    end
    remove_column :employees, :status
    rename_column :employees, :status_old, :status
  end
end
