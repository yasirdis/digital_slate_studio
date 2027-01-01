require "test_helper"

class CatalogModelsTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      name: "Catalog Owner",
      email: "cat.owner@example.com",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
  end

  test "catalog plans define exact INR pricing and explicit service rule" do
    expected = {
      "basic" => [1, 3900],
      "starter" => [3, 8900],
      "growth" => [8, 19900],
      "business" => [50, 49900],
      "enterprise" => [200, 149900]
    }
    expected.each do |key, (limit, paise)|
      plan = CatalogPlans.find(key)
      assert_equal limit, plan[:product_limit]
      assert_equal paise, plan[:price_paise]
      assert_equal limit, plan[:service_limit]
    end
    assert_equal false, CatalogPlans::AUTO_RENEW
  end

  test "catalog themes expose 46 distinct themes across 7 collections with unique layouts" do
    assert_equal 46, CatalogThemes.count
    assert_equal 46, CatalogThemes::IDS.uniq.size
    assert_equal 12, CatalogThemes.classic.size
    assert_equal 5, CatalogThemes.animated_3d.size
    assert_equal 17, CatalogThemes.by_collection("festival").size
    assert_equal 3, CatalogThemes.by_collection("generative").size
    assert_equal 3, CatalogThemes.by_collection("cinematic_3d").size
    assert_equal 3, CatalogThemes.by_collection("illustrated").size
    assert_equal 3, CatalogThemes.by_collection("product_showcase").size

    layouts = CatalogThemes.all.map { |t| t[:layout] }
    assert_equal 46, layouts.uniq.size

    %w[
      3d-premium-showcase
      futuristic-3d-store
      minimal-luxury
      interactive-product-gallery
      immersive-creative-catalog
      cinema-monolith-drift
      cinema-botanical-reclaim
      cinema-obsidian-eclipse
      showcase-blueprint-studio
      showcase-kinetic-custom
      showcase-studio-turntable
    ].each do |id|
      assert CatalogThemes.valid?(id), "Expected #{id} to be valid"
      assert CatalogThemes.animated_3d?(id), "Expected #{id} to enable 3D stage"
    end

    %w[
      festival-holi festival-diwali festival-eid festival-christmas festival-new-year
      festival-navratri festival-durga-puja festival-ganesh-chaturthi festival-raksha-bandhan
      festival-onam festival-pongal festival-makar-sankranti festival-baisakhi
      festival-independence-day festival-republic-day festival-valentines-day
      festival-wedding-anniversary gen-fractal-tree gen-sacred-lattice gen-orbital-flow
      story-artisan-journal story-pop-storybook story-retro-cause
    ].each do |id|
      assert CatalogThemes.valid?(id), "Expected #{id} to be valid"
      assert CatalogThemes.motion?(id), "Expected #{id} to enable motion"
    end

    assert_not CatalogThemes.animated_3d?("corporate-business")
    assert_not CatalogThemes.motion?("corporate-business")
  end

  test "catalog validates URL schemes, hex customization, and rejects SVG uploads" do
    cat = @user.catalogs.build(
      business_name: "Vertex Hardware",
      maps_url: "javascript:alert(1)",
      website: "ftp://example.com",
      social_links: { "instagram" => "javascript:void(0)" },
      customization: { "bg_color" => "not-a-color", "border_radius" => 999 }
    )
    assert_not cat.valid?
    assert cat.errors[:maps_url].any?
    assert cat.errors[:website].any?
    assert cat.errors[:social_links].any?

    cat.maps_url = "https://maps.google.com/?q=Pune"
    cat.website = "https://vertex.example"
    cat.social_links = { "instagram" => "https://instagram.com/vertex" }
    assert cat.valid?
    assert_equal 32, cat.effective_customization["border_radius"]
    assert_equal CatalogThemes.find("corporate-business")[:bg_color], cat.effective_customization["bg_color"]

    cat.save!
    assert_equal "vertex-hardware", cat.slug

    cat.logo.attach(io: StringIO.new("<svg></svg>"), filename: "evil.svg", content_type: "image/svg+xml")
    assert_not cat.valid?
    assert cat.errors[:logo].any?
  end

  test "catalog enforces product and service limits per plan" do
    cat = @user.catalogs.create!(business_name: "Limit Store", plan_key: "basic")
    assert_equal 1, cat.product_limit
    assert_equal 1, cat.service_limit
    assert cat.can_add_product?
    assert cat.can_add_service?

    cat.catalog_products.create!(name: "First Product", price_rupees: "499")
    assert_not cat.can_add_product?

    second = cat.catalog_products.build(name: "Second Product")
    assert_not second.valid?
    assert second.errors[:base].any?

    cat.catalog_services.create!(name: "First Service", duration: "60 mins")
    assert_not cat.can_add_service?

    second_srv = cat.catalog_services.build(name: "Second Service")
    assert_not second_srv.valid?
    assert second_srv.errors[:base].any?

    cat.apply_paid_plan!("starter")
    assert cat.can_add_product?
    assert cat.can_add_service?
    assert_equal 2, cat.remaining_product_slots
  end

  test "product computes discount percentage, parses specs and features, and builds safe WhatsApp link" do
    cat = @user.catalogs.create!(business_name: "Audio Lab", whatsapp: "919876543210", plan_key: "starter")
    prod = cat.catalog_products.create!(
      name: "Studio Monitor",
      price_rupees: "10000",
      discounted_price_rupees: "8000",
      sku: "SM-01",
      specifications_text: "Driver: 5 inch\nPower: 60W",
      features_text: "Flat response\nBalanced XLR"
    )
    assert prod.has_discount?
    assert_equal 20, prod.discount_percent
    assert_equal 2, prod.specs_list.size
    assert_equal 2, prod.features_list.size
    assert_includes prod.whatsapp_enquiry_url(catalog_url: "https://example.com/catalog/audio-lab"), "https://wa.me/919876543210"
  end

  test "QR code generator returns valid SVG and PNG binaries" do
    url = "https://digitalslate.com/catalog/vertex-hardware"
    svg = QrCodeGenerator.to_svg(url)
    assert svg.start_with?("<?xml")
    assert_includes svg, "<svg"
    assert_includes svg, "<rect"

    png = QrCodeGenerator.to_png(url)
    assert_equal "\x89PNG\r\n\x1A\n".b, png.byteslice(0, 8)
    assert_includes png, "IHDR".b
    assert_includes png, "IEND".b
  end

  test "catalog sanitizes image display settings and preserves them across theme switches" do
    cat = @user.catalogs.create!(
      business_name: "Lens Craft",
      theme_preset: "corporate-business",
      customization: {
        "image_settings" => {
          "logo" => { "fit" => "invalid", "pos_x" => "left", "pos_y" => "top", "aspect" => "1/1", "width_pct" => 10, "height_px" => 120, "zoom" => 999 },
          "product" => { "fit" => "contain", "pos_x" => "right", "pos_y" => "bottom", "aspect" => "3/4", "height_px" => 0, "zoom" => 135 }
        }
      }
    )

    logo_s = cat.image_setting("logo")
    assert_equal "contain", logo_s["fit"] # invalid rejected -> default
    assert_equal "left", logo_s["pos_x"]
    assert_equal "top", logo_s["pos_y"]
    assert_equal 30, logo_s["width_pct"] # clamped to min 30
    assert_equal 120, logo_s["height_px"]
    assert_equal 250, logo_s["zoom"] # clamped to max 250

    prod_s = cat.image_setting("product")
    assert_equal "contain", prod_s["fit"]
    assert_equal "3/4", prod_s["aspect"]
    assert_equal 135, prod_s["zoom"]

    vars = cat.inline_style_vars
    assert_includes vars, "--cat-product-fit: contain"
    assert_includes vars, "--cat-product-pos: right bottom"
    assert_includes vars, "--cat-product-aspect: 3 / 4"
    assert_includes vars, "--cat-product-zoom: 1.35"

    # Switching theme must preserve user's image display settings
    cat.apply_theme_defaults!("festival-diwali")
    assert_equal "festival-diwali", cat.theme_preset
    assert_equal "contain", cat.image_setting("product")["fit"]
    assert_equal "3/4", cat.image_setting("product")["aspect"]
  end
end
