class Rolls::Roll < ActiveInteraction::Base
  object :game

  SLOTS = 3
  SYMBOLS = %w[🍋 🍊 🍉 🍒].freeze
  REWARDS = { '🍋' => 10, '🍊' => 20, '🍉' => 30, '🍒' => 40 }.freeze
  ROLL_COST = 1

  validates :game, presence: true
  validate :game_has_enough_balance

  def execute
    Game.transaction do
      game.lock!
      game.update!(game_balance: game.game_balance - ROLL_COST)

      roll = perform_roll_with_possible_cheat

      if roll[:winning]
        game.update!(game_balance: game.game_balance + roll[:reward])
      end

      # persist roll record
      game.rolls.create!(
        result: roll[:result].join,
        reward: roll[:reward],
        winning: roll[:winning]
      )

      # return the structured result
      roll.merge(game_balance: game.game_balance)
    end
  end

  private

  def game_has_enough_balance
    errors.add(:game, "insufficient balance") if game.game_balance < ROLL_COST
  end

  def perform_roll_with_possible_cheat
    initial = random_roll
    winning = winning?(initial)
    return build_roll(initial, winning, false) if game.game_balance < 40 || !winning

    chance = game.game_balance < 60 ? 0.3 : 0.6
    if rand < chance
      reroll = random_roll
      return build_roll(reroll, winning?(reroll), true)
    else
      build_roll(initial, winning, false)
    end
  end

  def random_roll
    Array.new(SLOTS) { SYMBOLS.sample }
  end

  def winning?(symbols)
    symbols.uniq.length == 1
  end

  def build_roll(symbols, winning, cheated)
    {
      result: symbols,
      winning: winning,
      reward: winning ? REWARDS[symbols.first] : 0,
      cheated: cheated
    }
  end
end
