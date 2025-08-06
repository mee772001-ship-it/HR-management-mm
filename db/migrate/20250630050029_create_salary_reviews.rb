class CreateSalaryReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :salary_reviews do |t|
      t.references :employee, null: false, foreign_key: true
      t.date :reviewed_date, null: false
      t.decimal :previous_salary, precision: 10, scale: 2
      t.decimal :new_salary, precision: 10, scale: 2
      t.decimal :increase_amount, precision: 10, scale: 2
      t.date :next_review_date

      t.timestamps
    end
  end
end
