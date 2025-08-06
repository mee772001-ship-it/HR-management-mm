class CreatePerformanceReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :performance_reviews do |t|
      t.references :employee, null: false, foreign_key: true

      t.date :review_date
      t.text :comments
      t.integer :score
      t.string :category
t.references :reviewer, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
