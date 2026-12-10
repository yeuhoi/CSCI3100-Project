class User < ApplicationRecord
  CUHK_EMAIL = /\A[a-z0-9_+%-]+(?:\.[a-z0-9_+%-]+)*@(?:link\.)?cuhk\.edu\.hk\z/i

  has_secure_password
  belongs_to :facility, optional: true
  has_many :reports, class_name: "Item", foreign_key: :reporter_id
  has_many :claims
  normalizes :email, with: ->(email) { email.strip.downcase }
  with_options on: :campus_registration do
    validates :name, presence: true, length: { maximum: 80 }
    validates :email, format: { with: CUHK_EMAIL, message: "must be a CUHK email address" },
                      length: { maximum: 254 }, uniqueness: true
    validates :password, length: { minimum: 12 }
    validates :password_confirmation, presence: true
  end

  def manages?(item)
    facility_id.present? && facility_id == item.facility_id
  end
end
