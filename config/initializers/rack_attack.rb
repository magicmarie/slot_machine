class Rack::Attack
  throttle('rolls/ip', limit: 10, period: 1.second) do |req|
    req.ip if req.path.start_with?('/games') && req.post?
  end
end
