# Seed demo data for local development (idempotent, secular sample card).
demo_password = ENV.fetch("DEMO_USER_PASSWORD", "DigitalSlate!2026")

user = User.find_or_create_by!(email: "hello@alnoorbakery.in") do |u|
  u.name = "Al-Noor Bakery"
  u.phone = "+91 98765 43210"
  u.password = demo_password
  u.password_confirmation = demo_password
  u.role = :customer
end

card = user.visiting_cards.find_or_create_by!(slug: "al-noor-bakery") do |c|
  c.business_name = "Al-Noor Bakery"
  c.tagline = "Fresh Breads, Cakes & Savories"
  c.phone = "+91 98765 43210"
  c.whatsapp = "919876543210"
  c.email = "hello@alnoorbakery.in"
  c.address = "Main Market Road, New Delhi"
  c.maps_url = "https://maps.google.com/?q=New+Delhi"
  c.primary_color = "#0F172A"
  c.accent_color = "#2563EB"
  c.theme_preset = "slate"
  c.feature_flags = VisitingCard::DEFAULT_FEATURE_FLAGS.dup
  c.status = :active
  c.expires_at = 30.days.from_now
end

if card.payments.empty?
  card.payments.create!(
    user: user,
    amount_paise: VisitingCard::MONTHLY_PRICE_PAISE,
    currency: "INR",
    payment_method: "upi",
    gateway: "razorpay",
    gateway_order_id: "order_seed_alnoor_001",
    gateway_payment_id: "pay_seed_alnoor_001",
    status: :paid,
    paid_at: Time.current,
    period_days: 30,
    metadata: { "billing_type" => "manual_one_time", "auto_renew" => false }
  )
end
