class AddUserToEmployees < ActiveRecord::Migration[7.1] # or your version
  def change
    add_reference :employees, :user, foreign_key: true, null: true
  end
end
