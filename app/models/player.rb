class Player < ApplicationRecord
  has_many :games, dependent: :destroy

  validates :token, presence: true, uniqueness: true
  validates :bank_balance, numericality: { greater_than_or_equal_to: 0 }

  def deposit!(amount)
    update!(bank_balance: bank_balance + amount)
  end

  def withdraw!(amount)
    raise "Insufficient funds" if bank_balance < amount
    update!(bank_balance: bank_balance - amount)
  end
end

