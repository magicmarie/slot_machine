require 'rails_helper'

RSpec.describe Roll, type: :interaction do
  let(:player) { Player.create!(token: SecureRandom.hex(16), bank_balance: 50) }
  let(:game)   { player.games.create!(game_balance: initial_balance, active: true) }

  describe "#execute" do
    context "when game balance is enough for a roll" do
      let(:initial_balance) { 10 }

      it "deducts the roll cost from the game balance" do
        result = Rolls::Roll.run(game: game)
        expect(game.reload.game_balance).to eq(initial_balance - 1 + result.result[:reward])
      end

      it "returns a valid roll result with 3 symbols" do
        result = Rolls::Roll.run(game: game)
        expect(result.result[:result].size).to eq(3)
        expect(result.result[:result].all? { |s| Rolls::Roll::SYMBOLS.include?(s) }).to be true
      end
    end

    context "when game balance is too low" do
      let(:initial_balance) { 0 }

      it "fails validation" do
        interaction = Rolls::Roll.run(game: game)
        expect(interaction.valid?).to be false
        expect(interaction.errors.full_messages).to include("Game insufficient balance")
      end
    end

    context "when a roll is winning" do
      let(:initial_balance) { 10 }

      before do
        # Stub random_roll to force a winning roll
        allow_any_instance_of(Rolls::Roll).to receive(:random_roll).and_return(%w[🍋 🍋 🍋])
      end

      it "awards the correct reward" do
        result = Rolls::Roll.run(game: game)
        expect(result.result[:winning]).to be true
        expect(result.result[:reward]).to eq(10)
        expect(game.reload.game_balance).to eq(initial_balance - 1 + 10)
      end
    end

    context "when cheating applies" do
      let(:initial_balance) { 50 } # high enough to trigger cheat logic

      it "may re-roll winning results according to cheat chance" do
        interaction = Rolls::Roll.new(game: game)

        # Force winning roll first
        allow(interaction).to receive(:random_roll).and_return(%w[🍒 🍒 🍒])
        # Force rand < 1 to ensure cheat triggers
        allow(interaction).to receive(:rand).and_return(0.5)

        interaction.run
        roll = game.rolls.last
        expect(roll.winning).to be true
        expect(roll.result.size).to eq(3)
      end
    end
  end
end
