class AddStatusEnumToEmployees < ActiveRecord::Migration[7.1]
  def up
    add_column :employees, :status_enum, :integer, default: 0, null: false

    say_with_time "Migrating old status values to status_enum" do
      Employee.reset_column_information
      Employee.find_each do |e|
        new_status = case e.status
        when "working" then 0   # active
        when "resigned" then 1
        when "fired" then 2
        else 0                 # default active
        end
        e.update_column(:status_enum, new_status)
      end
    end
  end

  def down
    remove_column :employees, :status_enum
  end
end
