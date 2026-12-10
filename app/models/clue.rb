class Clue < ApplicationRecord
  MAX_LENGTH = 500

  belongs_to :item
  belongs_to :user
  normalizes :body, with: ->(value) { value.strip }
  validates :body, presence: true, length: { maximum: MAX_LENGTH }

  def author_label
    user.name if user.email.end_with?("@demo.test")
  end
end
