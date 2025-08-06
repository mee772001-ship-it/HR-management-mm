class RemoveCreatorIdFromAnnouncements < ActiveRecord::Migration[8.0]
  def change
    remove_column :announcements, :creator_id, :integer
  end
end
