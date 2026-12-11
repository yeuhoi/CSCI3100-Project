module ApplicationHelper
  def report_facility_options
    facilities = Facility.order(:name).pluck(:name, :id).to_h
    desks = Facility.staffed.order(:name).pluck(:name, :id).to_h
    groups = { "Staffed desks" => desks.to_a }
    remaining = facilities.except(*desks.keys)

    CampusDirectory::FACILITY_GROUPS.each do |label, names|
      choices = names.sort.filter_map do |name|
        id = remaining.delete(name)
        [name, id] if id
      end
      groups[label] = choices if choices.any?
    end

    groups["Other facilities"] = remaining.to_a if remaining.any?
    groups.reject { |_label, choices| choices.empty? }
  end
end
