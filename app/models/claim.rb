class Claim < ApplicationRecord
  belongs_to :item
  belongs_to :user
  validates :evidence, :contact, presence: true
  validates :user_id, uniqueness: { scope: :item_id, message: "already has a claim on this item" }
end
