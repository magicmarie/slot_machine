class Roll < ApplicationRecord
  belongs_to :game
  validates :result, presence: true
  validates :reward, numericality: { greater_than_or_equal_to: 0 }
end

