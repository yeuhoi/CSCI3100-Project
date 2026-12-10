class AddPasswordSetAtToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :password_set_at, :datetime
  end
end
