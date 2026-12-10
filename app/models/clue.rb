class Clue < ApplicationRecord
  MAX_LENGTH = 500
  MAX_PHOTO_SIZE = 4.megabytes
  PHOTO_TYPES = %w[image/jpeg image/png].freeze

  belongs_to :item
  belongs_to :user
  has_one_attached :photo
  normalizes :body, with: ->(value) { value.to_s.strip }, apply_to_nil: true
  validates :body, length: { maximum: MAX_LENGTH }
  before_validation { self.body = "" if body.nil? }
  validate :validate_content

  def author_label
    user.name if user.email.end_with?("@demo.test")
  end

  private

  def validate_content
    errors.add(:body, "can’t be blank unless you attach a photo") if body.blank? && !photo.attached?
    return unless photo.attached?
    return if PHOTO_TYPES.include?(photo.content_type) && photo.byte_size <= MAX_PHOTO_SIZE

    errors.add(:photo, "must be a JPEG or PNG up to 4 MB")
  end

end
