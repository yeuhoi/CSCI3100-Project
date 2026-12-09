class User < ApplicationRecord
  has_secure_password
  belongs_to :facility, optional: true
  has_many :reports, class_name: "Item", foreign_key: :reporter_id
  has_many :claims
  normalizes :email, with: ->(email) { email.strip.downcase }
  def affiliation
    email.end_with?("@cuhk.edu.hk") ? "Staff" : "Student"
  end

  def manages?(item)
    facility_id.present? && facility_id == item.facility_id
  end
end
