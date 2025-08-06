class FixLeaveRequestsForeignKeys < ActiveRecord::Migration[8.0]
  def up
    rename_table :leave_requests, :old_leave_requests

    create_table :leave_requests do |t|
      t.references :employee, null: false, foreign_key: { to_table: :employees }
      t.date :start_date
      t.date :end_date
      t.text :reason
      t.string :status
      t.integer :manager_id
      t.references :leave_type, foreign_key: true

      t.timestamps
    end

    add_foreign_key :leave_requests, :users, column: :manager_id

    # Only copy rows where employee_id exists in employees table
    execute <<-SQL.squish
      INSERT INTO leave_requests (id, employee_id, start_date, end_date, reason, status, manager_id, leave_type_id, created_at, updated_at)
      SELECT id, employee_id, start_date, end_date, reason, status, manager_id, leave_type_id, created_at, updated_at
      FROM old_leave_requests
      WHERE employee_id IN (SELECT id FROM employees);
    SQL

    drop_table :old_leave_requests
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
