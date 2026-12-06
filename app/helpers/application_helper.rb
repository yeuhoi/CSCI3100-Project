module ApplicationHelper
  CAMPUS_PLACES = JSON.parse(Rails.root.join("config/campus_places.json").read).freeze
end
