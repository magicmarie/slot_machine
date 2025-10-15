class Game < ApplicationRecord
  belongs_to :player
  has_many :rolls, dependent: :destroy

  scope :active, -> { where(active: true) }

  validates :game_balance, numericality: { greater_than_or_equal_to: 0 }

  # cash out with transaction
  def cash_out!
    Player.transaction do
      player.deposit!(game_balance)
      update!(game_balance: 0, active: false)
    end
  end
end
