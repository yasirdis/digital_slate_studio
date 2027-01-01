require "test_helper"

class CatalogFlowsTest < ActionDispatch::IntegrationTest
  setup do
    @webhook_secret = "catalog_webhook_secret_test_123"
    @prev_secret = ENV["PAYMENT_WEBHOOK_SECRET"]
    ENV["PAYMENT_WEBHOOK_SECRET"] = @webhook_secret

    @owner = User.create!(
      name: "Bright Studio",
      email: "cat.flow@example.com",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
    @other = User.create!(
      name: "Intruder User",
      email: "cat.intruder@example.com",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
  end

  teardown do
    ENV["PAYMENT_WEBHOOK_SECRET"] = @prev_secret
  end

  test "full catalog lifecycle: create, add product & service, customize, preview, upgrade via HMAC webhook, public & QR" do
    post login_path, params: { identifier: @owner.email, password: "StrongPassword!1" }
    assert_redirected_to dashboard_path

    # Dashboard & index
    get catalogs_path
    assert_response :success
    assert_includes response.body, "Digital Product &amp; Service Catalogs"

    # Create catalog (always starts on basic draft)
    post catalogs_path, params: {
      catalog: {
        business_name: "Sunrise Bakery",
        tagline: "Artisan Breads & Cakes",
        short_intro: "Baked fresh daily since 2012.",
        whatsapp: "919876543210",
        theme_preset: "restaurant-bakery",
        plan_key: "enterprise", # must be ignored server-side on create
        status: "active" # must be ignored server-side on create
      }
    }
    catalog = Catalog.find_by!(business_name: "Sunrise Bakery")
    assert catalog.draft?
    assert_equal "basic", catalog.plan_key
    assert_redirected_to catalog_path(catalog)

    # Add product & service
    post catalog_products_path(catalog), params: {
      catalog_product: {
        name: "Sourdough Loaf",
        short_description: "Naturally leavened crust",
        price_rupees: "250",
        discounted_price_rupees: "199",
        specifications_text: "Weight: 500g\nFlour: Organic Wheat",
        has_detail_page: true
      }
    }
    product = catalog.catalog_products.find_by!(name: "Sourdough Loaf")

    post catalog_services_path(catalog), params: {
      catalog_service: {
        name: "Custom Cake Design",
        duration: "48 hours",
        price_label: "Starting from ₹1,200",
        has_detail_page: true
      }
    }
    service = catalog.catalog_services.find_by!(name: "Custom Cake Design")

    # Studio editor & standalone preview
    get edit_catalog_path(catalog)
    assert_response :success
    assert_includes response.body, "1. Profile"
    assert_includes response.body, "2. Design"
    assert_includes response.body, "3. Layout"
    assert_includes response.body, "4. Visibility"
    assert_not_includes response.body, "onclick="

    get preview_catalog_path(catalog)
    assert_response :success
    assert_includes response.body, "Desktop View"
    assert_includes response.body, "Mobile View"
    assert_not_includes response.body, "Open Editor"

    # Draft catalog is hidden publicly
    get public_catalog_path(catalog.slug)
    assert_response :not_found

    # Upgrade to Growth (₹199 = 19900 paise) — client amount tamper ignored
    post checkout_catalog_path(catalog), params: { plan_key: "growth", amount_paise: 1, payment_method: "upi" }
    assert_redirected_to plan_catalog_path(catalog)

    pmt = catalog.payments.order(:created_at).last
    assert_equal 19900, pmt.amount_paise
    assert pmt.pending?

    payload = {
      event: "payment.captured",
      order_id: pmt.gateway_order_id,
      payment_id: "pay_cat_001",
      amount_paise: 19900
    }.to_json
    sig = OpenSSL::HMAC.hexdigest("SHA256", @webhook_secret, payload)
    post webhooks_payments_path, params: payload, headers: { "CONTENT_TYPE" => "application/json", "X-Razorpay-Signature" => sig }
    assert_response :ok

    catalog.reload
    assert catalog.live?
    assert_equal "growth", catalog.plan_key
    assert_equal 8, catalog.product_limit

    # Public catalog + dedicated product & service pages + QR downloads
    delete logout_path

    get public_catalog_path(catalog.slug)
    assert_response :success
    assert_includes response.body, "Sunrise Bakery"
    assert_includes response.body, "Sourdough Loaf"
    assert_includes response.body, "Custom Cake Design"
    assert_not_includes response.body, "onclick="

    get public_catalog_product_path(catalog.slug, product.slug)
    assert_response :success
    assert_includes response.body, "Sourdough Loaf"
    assert_includes response.body, "Organic Wheat"

    get public_catalog_service_path(catalog.slug, service.slug)
    assert_response :success
    assert_includes response.body, "Custom Cake Design"
    assert_includes response.body, "48 hours"

    get public_catalog_qr_path(catalog.slug, format: :svg)
    assert_response :success
    assert_includes response.content_type, "image/svg+xml"

    get public_catalog_qr_path(catalog.slug, format: :png)
    assert_response :success
    assert_includes response.content_type, "image/png"
    assert_equal "\x89PNG\r\n\x1A\n".b, response.body.byteslice(0, 8)
  end

  test "IDOR prevention protects owner catalogs from other users" do
    catalog = @owner.catalogs.create!(business_name: "Private Catalog", status: :draft)
    post login_path, params: { identifier: @other.email, password: "StrongPassword!1" }

    get catalog_path(catalog)
    assert_response :not_found

    get edit_catalog_path(catalog)
    assert_response :not_found

    patch catalog_path(catalog), params: { catalog: { business_name: "Hijacked" } }
    assert_response :not_found
    assert_equal "Private Catalog", catalog.reload.business_name
  end

  test "public catalog hides sections cleanly when visibility flags are disabled" do
    catalog = @owner.catalogs.create!(
      business_name: "Minimal Studio",
      short_intro: "Secret intro text",
      status: :active,
      visibility_flags: { "products_section" => false, "services_section" => false, "short_intro" => false }
    )
    catalog.catalog_products.create!(name: "Hidden Product")

    get public_catalog_path(catalog.slug)
    assert_response :success
    assert_includes response.body, "Minimal Studio"
    assert_not_includes response.body, "Secret intro text"
    assert_not_includes response.body, "Hidden Product"
  end

  test "all 5 3D animated catalog themes render featured stage cleanly with zero inline onclick" do
    catalog = @owner.catalogs.create!(
      business_name: "Prism Lab",
      tagline: "Next-gen hardware showcase",
      plan_key: "growth",
      status: :active
    )
    catalog.catalog_products.create!(
      name: "Aero Earbuds Pro",
      short_description: "Spatial audio with active noise cancellation",
      price_rupees: "7999",
      discounted_price_rupees: "5999",
      featured: true,
      has_detail_page: true
    )

    get themes_catalogs_path
    assert_response :success
    assert_includes response.body, "Explore 46 Catalog Themes"
    assert_includes response.body, "Festivals &amp; Celebrations (17)"
    assert_includes response.body, "Generative Art (3)"
    assert_includes response.body, "Cinematic 3D Horizons (3)"
    assert_includes response.body, "Illustrated Storytelling (3)"
    assert_includes response.body, "Premium Product Showcase (3)"
    assert_not_includes response.body, "onclick="

    %w[
      3d-premium-showcase
      futuristic-3d-store
      minimal-luxury
      interactive-product-gallery
      immersive-creative-catalog
      cinema-monolith-drift
      showcase-studio-turntable
    ].each do |theme_id|
      catalog.update!(theme_preset: theme_id)
      get public_catalog_path(catalog.slug)
      assert_response :success
      assert_includes response.body, "cat-theme-#{theme_id}"
      assert_includes response.body, 'data-cat-3d="true"'
      assert_includes response.body, "cat-f3d-section"
      assert_includes response.body, "Aero Earbuds Pro"
      assert_not_includes response.body, "onclick="
    end
  end

  test "all 17 festival, 3 generative, and 3 illustrated catalog themes render cleanly" do
    catalog = @owner.catalogs.create!(
      business_name: "Utsav Craft House",
      plan_key: "growth",
      status: :active
    )
    catalog.catalog_products.create!(name: "Artisan Brass Lamp", price_rupees: "1499", featured: true)

    sample_themes = CatalogThemes.by_collection("festival").map { |t| t[:id] } +
                    CatalogThemes.by_collection("generative").map { |t| t[:id] } +
                    CatalogThemes.by_collection("illustrated").map { |t| t[:id] }

    sample_themes.each do |theme_id|
      catalog.update!(theme_preset: theme_id)
      get public_catalog_path(catalog.slug)
      assert_response :success
      assert_includes response.body, "cat-theme-#{theme_id}"
      assert_includes response.body, "Artisan Brass Lamp"
      assert_not_includes response.body, "onclick="
    end
  end
end
