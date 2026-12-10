class Item < ApplicationRecord
  class InvalidAction < StandardError; end
  CATEGORIES = %w[Electronics Accessories Stationery Clothing Other].freeze
  STATUSES = ["notice", "recovered", "awaiting receipt", "available", "claim-pending", "collected"].freeze
  belongs_to :reporter, class_name: "User"
  belongs_to :facility
  has_many :claims
  has_many :clues
  has_one_attached :photo
  UNKNOWN_LOCATION = "Location unknown"
  normalizes :location, with: ->(value) {
    value.to_s.lines.map(&:strip).reject(&:empty?).uniq.join("\n").presence || UNKNOWN_LOCATION
  }, apply_to_nil: true
  before_validation { self.location = UNKNOWN_LOCATION if location.blank? }
  validates :title, presence: true
  validates :kind, inclusion: { in: %w[lost found] }
  validates :category, inclusion: { in: CATEGORIES }
  before_validation(on: :create) { self.status = kind == "lost" ? "notice" : "awaiting receipt" }
  validate do
    if photo.attached?
      errors.add(:photo, "must be a JPEG or PNG under 5 MB") unless %w[image/jpeg image/png].include?(photo.content_type) && photo.byte_size <= 5.megabytes
    end
  end

  def recover!
    with_lock do
      raise InvalidAction, "Only an open lost notice can be marked as recovered." unless kind == "lost" && status == "notice"
      update!(status: "recovered")
    end
  end

  def receive!(place)
    with_lock do
      raise InvalidAction, "Only an unreceived found item can be received." unless status == "awaiting receipt"
      raise InvalidAction, "Enter the holding location." if place.blank?
      update!(holding_location: place, status: "available")
    end
  end

  def claim!(user, details)
    with_lock do
      raise InvalidAction, "This item is closed to new claims." unless %w[available claim-pending].include?(status) && !claims.exists?(status: "approved")
      claims.create!(details.merge(user: user))
      update!(status: "claim-pending")
    end
  end

  def review!(claim_id, decision, reviewer:)
    with_lock do
      raise InvalidAction, "Only this facility’s staff can review claims." unless reviewer.manages?(self)
      claim = claims.find(claim_id)
      raise InvalidAction, "Another staff member must review your claim." if claim.user_id == reviewer.id
      raise InvalidAction, "This claim has already been reviewed." unless status == "claim-pending" && claim.status == "pending"
      case decision
      when "approve"
        claim.update!(status: "approved")
        claims.where(status: "pending").update_all(status: "declined", updated_at: Time.current)
      when "decline"
        claim.update!(status: "declined")
        update!(status: "available") unless claims.exists?(status: "pending")
      else
        raise InvalidAction, "Choose approve or decline."
      end
    end
  end

  belongs_to :collected_by, class_name: "User", optional: true

  def collect!(staff)
    with_lock do
      raise InvalidAction, "Collection requires an approved claim." unless status == "claim-pending" && claims.exists?(status: "approved")
      raise InvalidAction, "Only this facility’s staff can record collection." unless staff.manages?(self)
      update!(status: "collected", collected_at: Time.current, collected_by: staff)
    end
  end
end
