class CreateLeaveTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :leave_types do |t|
      t.string :name
      t.integer :default_quota
      t.boolean :carry_forward_allowed

      t.timestamps
    end
  end
end
