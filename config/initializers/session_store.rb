# Secure session cookie configuration.
# HttpOnly prevents client-side JS from reading session cookies.
# SameSite=Lax protects against CSRF while preserving top-level navigation.
# Secure restricts cookie transmission to HTTPS in production.
Rails.application.config.session_store :cookie_store,
  key: "_digitalslate_session",
  httponly: true,
  same_site: :lax,
  secure: Rails.env.production?
