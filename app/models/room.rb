class Room < ApplicationRecord
  has_many :messages, dependent: :destroy, inverse_of: :room

  validates :name, presence: true, length: { maximum: 40 },
                   uniqueness: { case_sensitive: false }
end
