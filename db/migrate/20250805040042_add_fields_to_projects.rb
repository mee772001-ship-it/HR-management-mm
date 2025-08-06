class AddFieldsToProjects < ActiveRecord::Migration[8.0]
  def change
    add_column :projects, :description, :text
    add_column :projects, :start_date, :date
    add_column :projects, :end_date, :date
    add_column :projects, :status, :string
  end
end
