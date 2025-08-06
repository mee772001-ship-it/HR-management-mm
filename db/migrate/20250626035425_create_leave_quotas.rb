class CreateLeaveQuotas < ActiveRecord::Migration[8.0]
  def change
    create_table :leave_quotas do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :leave_type, null: false, foreign_key: true
      t.integer :year, null: false
      t.integer :quota, null: false
      t.integer :used, null: false, default: 0

      t.timestamps
    end
  end
end
