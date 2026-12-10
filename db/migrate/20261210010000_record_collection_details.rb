class RecordCollectionDetails < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :collected_at, :datetime
    add_reference :items, :collected_by, foreign_key: { to_table: :users }
  end
end
