class AddEmailVerification < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :email_verified_at, :datetime
    create_table :email_challenges do |t|
      t.string :email, null: false
      t.string :digest, null: false
      t.datetime :expires_at, null: false
      t.integer :attempts, default: 0, null: false
    end
    add_index :email_challenges, :email, unique: true
  end
end
