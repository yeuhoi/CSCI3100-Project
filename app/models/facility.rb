class Facility < ApplicationRecord
  has_many :items
  has_many :staff, class_name: "User"

  scope :staffed, -> { where(id: User.select(:facility_id)) }
end
