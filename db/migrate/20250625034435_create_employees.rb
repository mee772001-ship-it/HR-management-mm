class CreateEmployees < ActiveRecord::Migration[7.0]
  def change
    create_table :employees do |t|
      t.string :name, null: false
      t.string :email, null: false, index: { unique: true }
      t.string :phone
      t.text :address
      t.date :dob
      t.string :position
      t.string :department
      t.date :hire_date
      t.integer :status, null: false, default: 0 # default working

      t.timestamps
    end
  end
end
