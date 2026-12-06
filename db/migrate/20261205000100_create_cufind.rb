class CreateCufind < ActiveRecord::Migration[8.1]
  def change
    create_table(:facilities) { |t| t.string :name, null: false }
    add_index :facilities, :name, unique: true
    create_table :users do |t|
      t.string :email, null: false
      t.string :name, null: false
      t.string :password_digest, null: false
      t.references :facility, foreign_key: true
    end
    add_index :users, :email, unique: true
    create_table :items do |t|
      t.references :facility, null: false, foreign_key: true
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      %i[kind title category location status].each { |key| t.string key, null: false }
      t.string :holding_location
      t.text :description
      t.timestamps
    end
    add_check_constraint :items, "(kind = 'lost' AND status = 'notice') OR (kind = 'found' AND status IN ('awaiting receipt','available','claim-pending','collected'))"
    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :evidence, null: false
      t.string :contact, null: false
      t.string :status, null: false, default: "pending"
      t.timestamps
    end
    add_index :claims, [:item_id, :user_id], unique: true
    add_index :claims, :item_id, unique: true, where: "status = 'approved'", name: "one_approved_claim_per_item"
    add_check_constraint :claims, "status IN ('approved','pending','declined')"
  end
end
