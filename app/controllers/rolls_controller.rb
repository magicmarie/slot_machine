class RollsController < ApplicationController
  def create
    game = current_player.games.find(params[:game_id])
    roll = Rolls::Roll.run(game: game)

    if roll.valid?
      render json: roll.result
    else
      render json: { error: roll.errors.full_messages.join(", ") }, status: :unprocessable_entity
    end
  end
end
