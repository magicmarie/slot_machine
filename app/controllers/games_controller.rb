class GamesController < ApplicationController
  ENTRY_FEE = 10

  def index
    @player = current_player
    @game = @player.games.active.last
  end

  def create
    player = current_player
    if player.bank_balance < ENTRY_FEE
      redirect_to root_path, alert: "Insufficient funds"
      return
    end

    Player.transaction do
      player.withdraw!(ENTRY_FEE)
      @game = player.games.create!(game_balance: ENTRY_FEE, active: true)
    end
    redirect_to game_path(@game)
  end

  def show
    @game = current_player.games.find(params[:id])
  end

  def destroy
    @game = current_player.games.find(params[:id])
    @game.cash_out!
    redirect_to root_path, notice: "Cashed out!"
  end
end
