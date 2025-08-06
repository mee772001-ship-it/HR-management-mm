class RenameProjectNameToNameInProjects < ActiveRecord::Migration[7.0]
  def change
    rename_column :projects, :project_name, :name
  end
end
