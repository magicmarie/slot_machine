class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :ensure_player!
  helper_method :current_player

  private

  def ensure_player!
    return if current_player

    token = SecureRandom.hex(16)
    player = Player.create!(token: token, bank_balance: 10)
    session[:player_token] = token
  end

  def current_player
    @current_player ||= Player.find_by(token: session[:player_token])
  end
end
