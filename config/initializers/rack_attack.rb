# Rack::Attack brute-force and abuse protection for authentication, password reset, and webhooks.
class Rack::Attack
  # Use Rails memory/cache store (Solid Cache in production, MemoryStore in dev/test).
  Rack::Attack.cache.store = Rails.env.test? ? ActiveSupport::Cache::MemoryStore.new : Rails.cache

  # Throttle login attempts by IP address (10 requests per minute).
  throttle("logins/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path == "/login" && req.post?
  end

  # Throttle login attempts by normalized email/phone identifier (5 requests per 5 minutes).
  throttle("logins/account", limit: 5, period: 5.minutes) do |req|
    if req.path == "/login" && req.post?
      req.params["identifier"].to_s.strip.downcase.presence ||
        req.params["email"].to_s.strip.downcase.presence
    end
  end

  # Throttle signup attempts by IP address (5 requests per 10 minutes).
  throttle("signups/ip", limit: 5, period: 10.minutes) do |req|
    req.ip if req.path == "/signup" && req.post?
  end

  # Throttle password reset requests by IP address (5 requests per 15 minutes).
  throttle("password_resets/ip", limit: 5, period: 15.minutes) do |req|
    req.ip if req.path.start_with?("/password/reset") && req.post?
  end

  # Throttle payment webhook endpoint by IP (60 requests per minute).
  throttle("webhooks/payments/ip", limit: 60, period: 1.minute) do |req|
    req.ip if req.path == "/webhooks/payments" && req.post?
  end

  self.throttled_responder = lambda do |request|
    match_data = request.env["rack.attack.match_data"] || {}
    retry_after = (match_data[:period] || 60).to_i
    [
      429,
      {
        "Content-Type" => "text/plain; charset=utf-8",
        "Retry-After" => retry_after.to_s
      },
      [ "Too many requests. Please wait a moment and try again.\n" ]
    ]
  end
end
