class AddCreatedByToAnnouncements < ActiveRecord::Migration[8.0]
  def change
    add_reference :announcements, :created_by, foreign_key: { to_table: :users }, null: true
  end
end
