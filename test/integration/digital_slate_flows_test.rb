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
end
