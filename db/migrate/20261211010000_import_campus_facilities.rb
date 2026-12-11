class ImportCampusFacilities < ActiveRecord::Migration[8.1]
  def up
    CampusDirectory.import_facilities!
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Campus facilities may be linked to reports."
  end
end
