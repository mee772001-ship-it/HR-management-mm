class CreateLeaveQuota < ActiveRecord::Migration[8.0]
  def change
    create_table :leave_quota do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :leave_type, null: false, foreign_key: true
      t.integer :year
      t.integer :quota
      t.integer :used

      t.timestamps
    end
  end
end
