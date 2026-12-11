module CampusDirectory
  PLACES = JSON.parse(Rails.root.join("config/campus_places.json").read).freeze
  LOCATION_ONLY_GROUPS = ["Outdoors & paths", "Transport & entrances", "Campus areas", "WMY Learning Commons"].freeze
  FACILITY_GROUPS = PLACES.except(*LOCATION_ONLY_GROUPS).freeze

  def self.import_facilities!
    rows = FACILITY_GROUPS.values.flatten.uniq.map { |name| { name: name } }
    Facility.insert_all(rows, unique_by: :name)
  end
end
