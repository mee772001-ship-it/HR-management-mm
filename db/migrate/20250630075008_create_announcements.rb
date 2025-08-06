class CreateAnnouncements < ActiveRecord::Migration[8.0]
  def change
    create_table :announcements do |t|
      t.string :title
      t.string :content
      t.references :creator, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
