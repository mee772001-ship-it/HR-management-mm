class AddMoreDetailsToEmployees < ActiveRecord::Migration[7.0]
  def change
    add_column :employees, :secondary_phone, :string
    add_column :employees, :current_address, :string
    add_column :employees, :probation_end_date, :date
    add_column :employees, :left_date, :date
    add_column :employees, :probation_salary, :decimal, precision: 10, scale: 2
    add_column :employees, :current_salary, :decimal, precision: 10, scale: 2
    add_column :employees, :notes, :text
    add_column :employees, :nrc, :string

    add_index :employees, :nrc, unique: true
  end
end
