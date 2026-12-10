class CreateClues < ActiveRecord::Migration[8.1]
  def change
    create_table :clues do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :body, limit: 500, null: false
      t.timestamps
    end
  end
end
