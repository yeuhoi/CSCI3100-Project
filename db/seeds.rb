CampusDirectory.import_facilities!

wmy, library = ["WMY Learning Commons", "University Library"].map { |name| Facility.find_or_create_by!(name: name) }
users = [["alex", nil], ["sam", nil], ["wmy", wmy], ["library", library]].to_h do |name, facility|
  user = User.find_or_initialize_by(email: "#{name}@demo.test")
  user.update!(name: name.capitalize, facility: facility, password: "CUFind-demo-26")
  [name, user]
end
[
  ["Graphing calculator", "found", "Electronics", "6/F · Group Study Room 2", wmy, "A calculator left on the study table.", "6/F · Lost and Found"],
  ["Canvas pencil case", "lost", "Stationery", "6/F · Printing station", wmy, "A small canvas case, last seen on Tuesday.", nil],
  ["Foldable umbrella", "found", "Accessories", "G/F · Reading area", library, "A compact umbrella in a fabric sleeve.", nil]
].each do |title, kind, category, location, facility, description, holding|
  next if users.fetch("alex").reports.exists?(title: title, facility: facility)
  item = users.fetch("alex").reports.create!(title: title, kind: kind, category: category, location: location, facility: facility, description: description)
  item.receive!(holding) if holding
end
