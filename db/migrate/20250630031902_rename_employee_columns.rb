class RenameEmployeeColumns < ActiveRecord::Migration[7.0]
  def change
    rename_column :employees, :dob, :date_of_birth
    rename_column :employees, :hire_date, :joined_date
    rename_column :employees, :address, :permenant_address
    rename_column :employees, :phone, :primary_phone
  end
end
