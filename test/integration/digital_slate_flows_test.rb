require "test_helper"

class DigitalSlateFlowsTest < ActionDispatch::IntegrationTest
  setup do
    @webhook_secret = "test_webhook_secret_key_12345"
    @prev_secret = ENV["PAYMENT_WEBHOOK_SECRET"]
    ENV["PAYMENT_WEBHOOK_SECRET"] = @webhook_secret

    @owner = User.create!(
      name: "Al-Noor Bakery",
      email: "owner.flow@example.com",
      phone: "+91 98765 00001",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
    @other = User.create!(
      name: "Other Shop",
      email: "other.flow@example.com",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
    @card = @owner.visiting_cards.create!(
      business_name: "Al-Noor Bakery",
      tagline: "Fresh Breads & Cakes",
      phone: "+91 98765 00001",
      whatsapp: "919876500001",
      email: "owner.flow@example.com",
      address: "Main Market Road",
      maps_url: "https://maps.google.com/?q=New+Delhi",
      status: :active,
      expires_at: 30.days.from_now
    )
  end

  teardown do
    ENV["PAYMENT_WEBHOOK_SECRET"] = @prev_secret
  end

  test "public homepage renders secular storefront and pricing" do
    get root_path
    assert_response :success
    assert_includes response.body, "DigitalSlate"
    assert_includes response.body, "₹20 / mo"
  end

  test "signup prevents role mass assignment and creates customer session" do
    post signup_path, params: {
      user: {
        name: "New Maker",
        email: "maker@example.com",
        password: "StrongPassword!1",
        password_confirmation: "StrongPassword!1",
        role: "admin"
      }
    }
    assert_redirected_to dashboard_path
    user = User.find_by!(email: "maker@example.com")
    assert user.customer?
  end

  test "login, platform hub dashboard, visiting cards dashboard, 4-tab studio, and preview-only view" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }
    assert_redirected_to dashboard_path
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Available Tools"
    assert_includes response.body, "Digital Visiting Cards"
    assert_includes response.body, "Product Pages &amp; Catalogues"
    assert_includes response.body, "Restaurant QR Menus"
    assert_includes response.body, "Business Pages"
    assert_not_includes response.body, "Open Card Editor"

    get visiting_cards_path
    assert_response :success
    assert_includes response.body, "Al-Noor Bakery"
    assert_includes response.body, "Open Card Editor"
    assert_includes response.body, "Browse"

    get edit_visiting_card_path(@card)
    assert_response :success
    assert_includes response.body, "1. Details"
    assert_includes response.body, "2. Branding"
    assert_includes response.body, "3. Features"
    assert_includes response.body, "4. Spec"
    assert_not_includes response.body, "onclick="

    get new_visiting_card_path
    assert_response :success
    assert_includes response.body, "1. Details"
    assert_includes response.body, "/c/your-slug"

    get preview_visiting_card_path(@card)
    assert_response :success
    assert_includes response.body, "Mobile View"
    assert_includes response.body, "Desktop View"
    assert_not_includes response.body, "Open Editor"
    assert_not_includes response.body, "Open Card Editor"
    assert_includes response.body, "Made with"
  end

  test "IDOR prevention blocks another user from accessing owner card" do
    post login_path, params: { identifier: @other.email, password: "StrongPassword!1" }
    assert_redirected_to dashboard_path

    get edit_visiting_card_path(@card)
    assert_response :not_found

    get preview_visiting_card_path(@card)
    assert_response :not_found

    patch visiting_card_path(@card), params: { visiting_card: { business_name: "Hacked" } }
    assert_response :not_found
    assert_equal "Al-Noor Bakery", @card.reload.business_name
  end

  test "mass assignment cannot override card status, expires_at, or user_id" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }
    draft = @owner.visiting_cards.create!(business_name: "Draft Shop", status: :draft)

    patch visiting_card_path(draft), params: {
      visiting_card: {
        business_name: "Draft Shop Updated",
        status: "active",
        expires_at: 10.years.from_now,
        user_id: @other.id
      }
    }
    assert_redirected_to edit_visiting_card_path(draft)
    draft.reload
    assert draft.draft?
    assert_nil draft.expires_at
    assert_equal @owner.id, draft.user_id
  end

  test "public card serves active card and hides draft or archived cards" do
    get public_card_path(@card.slug)
    assert_response :success
    assert_includes response.body, "Al-Noor Bakery"

    get public_card_vcard_path(@card.slug)
    assert_response :success
    assert_includes response.content_type, "text/vcard"
    assert_includes response.body, "FN:Al-Noor Bakery"

    draft = @owner.visiting_cards.create!(business_name: "Hidden Draft", status: :draft)
    get public_card_path(draft.slug)
    assert_response :not_found

    @card.archive!
    get public_card_path(@card.slug)
    assert_response :not_found
  end

  test "checkout computes amount server-side and webhook requires valid HMAC signature" do
    draft = @owner.visiting_cards.create!(business_name: "Checkout Shop", status: :draft)
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    # Attempt to tamper payment amount to 1 paise from browser
    post checkout_visiting_card_path(draft), params: { payment_method: "upi", amount_paise: 1 }
    assert_redirected_to renew_visiting_card_path(draft)

    payment = draft.payments.order(:created_at).last
    assert_equal 2000, payment.amount_paise
    assert payment.pending?

    payload = {
      event: "payment.captured",
      order_id: payment.gateway_order_id,
      payment_id: "pay_hmac_test_001",
      amount_paise: 2000
    }.to_json

    # Missing/invalid signature rejected
    post webhooks_payments_path, params: payload, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => "bad" }
    assert_response :unauthorized
    assert payment.reload.pending?

    # Tampered amount rejected even with valid signature
    bad_payload = {
      event: "payment.captured",
      order_id: payment.gateway_order_id,
      payment_id: "pay_hmac_test_002",
      amount_paise: 100
    }.to_json
    bad_sig = OpenSSL::HMAC.hexdigest("SHA256", @webhook_secret, bad_payload)
    post webhooks_payments_path, params: bad_payload, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => bad_sig }
    assert_response :unprocessable_entity
    assert payment.reload.pending?

    # Valid signature captures payment and extends validity by 30 days
    good_sig = OpenSSL::HMAC.hexdigest("SHA256", @webhook_secret, payload)
    post webhooks_payments_path, params: payload, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => good_sig }
    assert_response :ok
    assert payment.reload.paid?
    assert draft.reload.active?
    assert_in_delta 30.days.from_now.to_i, draft.expires_at.to_i, 120

    # Idempotent replay does not double-extend
    first_expiry = draft.expires_at
    post webhooks_payments_path, params: payload, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => good_sig }
    assert_response :ok
    assert_equal first_expiry.to_i, draft.reload.expires_at.to_i
  end

  test "settings updates profile and rotates password securely" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    patch settings_password_path, params: {
      current_password: "WrongPassword",
      user: { password: "NewStrongPassword!2", password_confirmation: "NewStrongPassword!2" }
    }
    assert_response :unprocessable_entity

    patch settings_password_path, params: {
      current_password: "StrongPassword!1",
      user: { password: "NewStrongPassword!2", password_confirmation: "NewStrongPassword!2" }
    }
    assert_redirected_to settings_path
    assert @owner.reload.authenticate("NewStrongPassword!2")
  end

  test "soft delete archives card without deleting record" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }
    delete visiting_card_path(@card)
    assert_redirected_to visiting_cards_path
    @card.reload
    assert @card.archived?
    assert_not_nil @card.archived_at
  end

  test "theme library page and theme-first card creation flow" do
    get themes_path
    assert_response :success
    assert_includes response.body, "Choose Your Visiting Card Theme"
    assert_includes response.body, "Holo Prism 3D"
    assert_includes response.body, "DigitalSlate Classic"
    assert_includes response.body, "Obsidian Flip Deck"
    assert_not_includes response.body, "onclick="

    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    # Default /visiting_cards/new opens on Step 1 (Theme Selection Library)
    get new_visiting_card_path
    assert_response :success
    assert_includes response.body, "Step 1 of 2: Choose Theme"
    assert_includes response.body, "Continue to Card Details"

    # Selecting a theme passes it directly into the form
    get new_visiting_card_path(theme: "obsidian-flip", step: "form")
    assert_response :success
    assert_includes response.body, "Obsidian Flip Deck"
    assert_includes response.body, "vc-layout-flip_3d"

    # Creating a card persists the selected theme and renders it on public /c/:slug
    post visiting_cards_path, params: {
      visiting_card: {
        business_name: "Prism Studio",
        tagline: "3D Motion Design",
        phone: "+91 98765 11111",
        theme_preset: "holo-prism",
        primary_color: "#0F172A",
        accent_color: "#38BDF8"
      }
    }
    created = VisitingCard.find_by!(business_name: "Prism Studio")
    assert_equal "holo-prism", created.theme_preset
    assert_equal "circle", created.logo_shape
    assert_redirected_to edit_visiting_card_path(created)

    patch visiting_card_path(created), params: {
      visiting_card: {
        logo_shape: "rectangle",
        feature_flags: { "logo" => "1", "qr" => "1" }
      }
    }
    assert_redirected_to edit_visiting_card_path(created)
    assert_equal "rectangle", created.reload.logo_shape

    created.extend_validity!(days: 30)
    get public_card_path(created.slug)
    assert_response :success
    assert_includes response.body, "vc-id-holo-prism"
    assert_includes response.body, "vc-logo-shape-rectangle"
    assert_includes response.body, "Prism Studio"
  end

  test "profession showcase themes render real data without hardcoded samples or empty sections" do
    showcase_ids = %w[
      aero-renewables medcare-pulse chalkboard-educator
      oxford-professor apex-closer boardroom-exec nexus-engineer
    ]
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    showcase_ids.each do |theme_id|
      card = @owner.visiting_cards.create!(
        business_name: "Real Org #{theme_id}",
        designation: (theme_id == "nexus-engineer" ? "Mechanical Engineer" : "Lead Specialist"),
        professional_title: (theme_id == "nexus-engineer" ? "HVAC & Thermal CAD" : nil),
        theme_preset: theme_id,
        status: :active,
        expires_at: 30.days.from_now
      )

      get public_card_path(card.slug)
      assert_response :success
      assert_includes response.body, "vc-id-#{theme_id}"
      assert_includes response.body, "Real Org #{theme_id}"
      assert_includes response.body, "ps-public-stage"
      assert_not_includes response.body, "29K+"
      assert_not_includes response.body, "Al-Noor Renewables"
      assert_not_includes response.body, "onclick="
      assert_includes response.body, "ps-stream-mechanical" if theme_id == "nexus-engineer"

      get preview_visiting_card_path(card)
      assert_response :success
      assert_includes response.body, "Mobile View"
      assert_includes response.body, "Desktop View"
      assert_not_includes response.body, "Open Editor"
    end
  end

  test "changing theme on an existing draft card preserves all existing fields and renders showcase previews" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    draft = @owner.visiting_cards.create!(
      business_name: "CareWell Diagnostics",
      full_name: "Dr. Meera Nair",
      tagline: "Preventive Health & Family Care",
      designation: "Chief Physician",
      professional_title: "MBBS, MD (Internal Medicine)",
      bio: "15+ years of compassionate primary care.",
      about_me: "Dedicated to preventive medicine and patient education.",
      business_description: "Modern diagnostic lab and outpatient clinic.",
      business_category: "Healthcare",
      established_year: 2015,
      business_hours: "Mon-Sat 9am-7pm",
      languages: "English, Hindi, Malayalam",
      services: ["General Consultation", "Cardiac Screening"],
      products: ["Annual Health Package"],
      phone: "+91 98765 22222",
      secondary_phone: "+91 98765 33333",
      whatsapp: "919876522222",
      email: "dr.meera@example.com",
      secondary_email: "appointments@example.com",
      address: "42 Park Avenue, Kochi",
      maps_url: "https://maps.google.com/?q=Kochi",
      business_website: "https://carewell.example",
      registration_number: "MED-8899",
      gst_number: "32AABCU9603R1ZM",
      theme_preset: "slate",
      status: :draft
    )
    draft.social_links.create!(link_kind: :predefined, platform: "linkedin", url: "https://linkedin.com/in/meera-nair")

    # Theme picker for existing card shows real data instead of placeholder address
    # AND includes consistent showcase hero/backdrop artwork in listing & preview modal.
    get themes_path(card_id: draft.id)
    assert_response :success
    assert_includes response.body, "Change Theme for CareWell Diagnostics"
    assert_includes response.body, "42 Park Avenue, Kochi"
    assert_not_includes response.body, "Main Market Road, City Center"
    assert_includes response.body, "tg-mini-ps-prop"
    assert_includes response.body, "data-modal-ps-hero=\"showcase_medical\""
    assert_includes response.body, "data-modal-ps-backdrop=\"showcase_medical\""
    assert_includes response.body, "ps-prop-turbine"

    # Standalone /themes when logged in lets user apply theme directly to existing card
    get themes_path
    assert_response :success
    assert_includes response.body, "Apply to Card"
    assert_includes response.body, "CareWell Diagnostics"

    # Applying profession showcase theme and standard theme preserves every single field
    %w[medcare-pulse aero-renewables chalkboard-educator oxford-professor apex-closer boardroom-exec nexus-engineer bento-noir].each do |new_theme|
      patch apply_theme_visiting_card_path(draft), params: { theme: new_theme }
      assert_redirected_to edit_visiting_card_path(draft)
      draft.reload

      assert_equal new_theme, draft.theme_preset
      assert draft.draft?
      assert_equal "CareWell Diagnostics", draft.business_name
      assert_equal "Dr. Meera Nair", draft.full_name
      assert_equal "Preventive Health & Family Care", draft.tagline
      assert_equal "Chief Physician", draft.designation
      assert_equal "MBBS, MD (Internal Medicine)", draft.professional_title
      assert_equal "15+ years of compassionate primary care.", draft.bio
      assert_equal "Dedicated to preventive medicine and patient education.", draft.about_me
      assert_equal "Modern diagnostic lab and outpatient clinic.", draft.business_description
      assert_equal "Healthcare", draft.business_category
      assert_equal 2015, draft.established_year
      assert_equal "Mon-Sat 9am-7pm", draft.business_hours
      assert_equal ["General Consultation", "Cardiac Screening"], draft.services_list
      assert_equal ["Annual Health Package"], draft.products_list
      assert_equal "42 Park Avenue, Kochi", draft.address
      assert_equal 1, draft.social_links.count

      follow_redirect!
      assert_response :success
      assert_includes response.body, "vc-id-#{new_theme}"
      assert_includes response.body, "CareWell Diagnostics"
      assert_includes response.body, "General Consultation"
      assert_includes response.body, "42 Park Avenue, Kochi"
      assert_includes response.body, "15+ years of compassionate primary care."
      assert_includes response.body, "ps-scene" if VisitingCardThemes.showcase?(new_theme)
    end

    # Invalid theme leaves card unchanged
    patch apply_theme_visiting_card_path(draft), params: { theme: "invalid-theme" }
    assert_redirected_to themes_path(card_id: draft.id)
    assert_equal "bento-noir", draft.reload.theme_preset

    # IDOR prevention: another user cannot change owner's card theme
    delete logout_path
    post login_path, params: { identifier: @other.email, password: "StrongPassword!1" }
    patch apply_theme_visiting_card_path(draft), params: { theme: "medcare-pulse" }
    assert_response :not_found
    assert_equal "bento-noir", draft.reload.theme_preset
  end

  test "sports broadcast theme renders real data consistently in listing, preview, and applied card" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    card = @owner.visiting_cards.create!(
      business_name: "Metro Cricket Academy",
      full_name: "Coach Vikram Rao",
      tagline: "High Performance Batting & Bowling",
      designation: "Head Cricket Coach",
      bio: "Former first-class player coaching youth squads.",
      services: ["1-on-1 Batting Drills", "Bowling Biomechanics"],
      products: ["Summer Camp Pass"],
      established_year: 2018,
      business_hours: "Mon-Sun 6am-8pm",
      phone: "+91 98765 44444",
      whatsapp: "919876544444",
      email: "vikram@cricket.example",
      address: "Stadium Road, Bengaluru",
      maps_url: "https://maps.google.com/?q=Bengaluru",
      theme_preset: "slate",
      status: :draft
    )

    # Apply sports-broadcast to existing draft card — preserves every field
    patch apply_theme_visiting_card_path(card), params: { theme: "sports-broadcast" }
    assert_redirected_to edit_visiting_card_path(card)
    card.reload
    assert_equal "sports-broadcast", card.theme_preset
    assert_equal "Metro Cricket Academy", card.business_name
    assert_equal "Coach Vikram Rao", card.full_name
    assert_equal "Head Cricket Coach", card.designation
    assert_equal ["1-on-1 Batting Drills", "Bowling Biomechanics"], card.services_list
    assert_equal "Stadium Road, Bengaluru", card.address

    # Theme listing & modal include matching sports emblem & real card data
    get themes_path(card_id: card.id)
    assert_response :success
    assert_includes response.body, "Sports Broadcast Lime"
    assert_includes response.body, "data-modal-ps-hero=\"showcase_sports\""
    assert_includes response.body, "data-sport-active=\"cricket\""
    assert_includes response.body, "Metro Cricket Academy"
    assert_not_includes response.body, "APEX FITNESS"
    assert_not_includes response.body, "Arena Complex"

    # Actual public & preview cards render sports broadcast layout with zero fake data
    card.extend_validity!(days: 30)
    [public_card_path(card.slug), preview_visiting_card_path(card)].each do |path|
      get path
      assert_response :success
      assert_includes response.body, "sp-card-frame"
      assert_includes response.body, "LIVE &bull; CRICKET"
      assert_includes response.body, "Metro Cricket Academy"
      assert_includes response.body, "1-on-1 Batting Drills"
      assert_includes response.body, "Stadium Road, Bengaluru"
      assert_includes response.body, "data-sport-active=\"cricket\""
      assert_not_includes response.body, "APEX FITNESS"
      assert_not_includes response.body, "4.9★"
      assert_not_includes response.body, "onclick="
    end

    # Sparse card hides empty stat grid / empty optional tabs
    sparse = @owner.visiting_cards.create!(
      business_name: "Solo Runner",
      theme_preset: "sports-broadcast",
      status: :active,
      expires_at: 30.days.from_now
    )
    get public_card_path(sparse.slug)
    assert_response :success
    assert_includes response.body, "Solo Runner"
    assert_not_includes response.body, "sp-stat-grid"
  end

  test "royal king neon renders 3D King reveal, real data, and preserves draft fields" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }

    draft = @owner.visiting_cards.create!(
      business_name: "Crown Advisory",
      full_name: "Rohan Mehta",
      tagline: "Strategic Ventures & Private Advisory",
      designation: "Managing Partner",
      bio: "Advising founders across technology and infrastructure.",
      services: ["M&A Strategy", "Board Advisory"],
      phone: "+91 98765 55555",
      whatsapp: "919876555555",
      email: "rohan@crown.example",
      business_website: "https://crown.example",
      address: "Nariman Point, Mumbai",
      maps_url: "https://maps.google.com/?q=Mumbai",
      theme_preset: "slate",
      status: :draft
    )

    patch apply_theme_visiting_card_path(draft), params: { theme: "royal-king-neon" }
    assert_redirected_to edit_visiting_card_path(draft)
    draft.reload
    assert_equal "royal-king-neon", draft.theme_preset
    assert_equal "Crown Advisory", draft.business_name
    assert_equal "Rohan Mehta", draft.full_name
    assert_equal ["M&A Strategy", "Board Advisory"], draft.services_list
    assert_equal "Nariman Point, Mumbai", draft.address

    get themes_path(card_id: draft.id)
    assert_response :success
    assert_includes response.body, "Royal King Neon"
    assert_includes response.body, "data-modal-ps-hero=\"showcase_royal_king\""
    assert_includes response.body, "ps-prop-royal-king"
    assert_not_includes response.body, "Aarav Rathore"

    draft.extend_validity!(days: 30)
    get public_card_path(draft.slug)
    assert_response :success
    assert_includes response.body, "rk-card-front"
    assert_includes response.body, "rk-card-back"
    assert_includes response.body, "rk-king-svg"
    assert_includes response.body, "data-rk-autoplay=\"true\""
    assert_includes response.body, "Crown Advisory"
    assert_includes response.body, "M&amp;A Strategy"
    assert_includes response.body, "Nariman Point, Mumbai"
    assert_not_includes response.body, "Aarav Rathore"
    assert_not_includes response.body, "onclick="

    # Editor mode starts revealed so user can edit immediately
    get edit_visiting_card_path(draft)
    assert_response :success
    assert_includes response.body, "data-rk-autoplay=\"false\""
    assert_includes response.body, "is-revealed"
    assert_includes response.body, "Crown Advisory"

    # Sparse card hides empty meta strip
    sparse = @owner.visiting_cards.create!(
      business_name: "Minimal Royal",
      theme_preset: "royal-king-neon",
      status: :active,
      expires_at: 30.days.from_now
    )
    get public_card_path(sparse.slug)
    assert_response :success
    assert_includes response.body, "Minimal Royal"
    assert_not_includes response.body, "rk-meta-list"
  end
end
