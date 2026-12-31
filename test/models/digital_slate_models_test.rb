require "test_helper"

class DigitalSlateModelsTest < ActiveSupport::TestCase
  test "user defaults to customer role and enforces strong password" do
    short = User.new(name: "Test", email: "short@example.com", password: "123", password_confirmation: "123")
    assert_not short.valid?
    assert short.errors[:password].any?

    user = User.create!(name: "Test Shop", email: "TEST@Example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    assert user.customer?
    assert_equal "test@example.com", user.email
    assert user.authenticate("StrongPassword!1")
    assert_not user.authenticate("wrong")
  end

  test "user password reset token stores SHA-256 digest and expires after 2 hours" do
    user = User.create!(name: "Reset User", email: "reset@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    raw_token = user.generate_password_reset_token!

    assert_not_equal raw_token, user.reload.reset_password_token
    assert_equal user.id, User.find_by_password_reset_token(raw_token)&.id

    user.update!(reset_password_sent_at: 3.hours.ago)
    assert_nil User.find_by_password_reset_token(raw_token)
  end

  test "visiting card validates safe maps_url scheme and hex colors" do
    user = User.create!(name: "Owner", email: "owner@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")

    card = user.visiting_cards.build(
      business_name: "Craft Studio",
      maps_url: "javascript:alert(1)",
      primary_color: "red;background:url(x)",
      accent_color: "#2563EB"
    )
    assert_not card.valid?
    assert card.errors[:maps_url].any?
    assert card.errors[:primary_color].any?

    card.maps_url = "https://maps.google.com/?q=Delhi"
    card.primary_color = "#0F172A"
    assert card.valid?
    card.save!
    assert_equal "craft-studio", card.slug
    assert_equal 2000, card.price_paise
    assert_includes card.to_vcard, "BEGIN:VCARD"
    assert_includes card.to_vcard, "FN:Craft Studio"
  end

  test "visiting card rejects SVG logos and accepts PNG logos under 2 MB" do
    user = User.create!(name: "Logo User", email: "logo@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    card = user.visiting_cards.create!(business_name: "Logo Shop")

    card.logo.attach(
      io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'><script>alert(1)</script></svg>"),
      filename: "evil.svg",
      content_type: "image/svg+xml"
    )
    assert_not card.valid?
    assert card.errors[:logo].any?

    png_bytes = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
    card.logo.attach(
      io: StringIO.new(png_bytes),
      filename: "logo.png",
      content_type: "image/png"
    )
    assert card.valid?
  end

  test "visiting card rejects oversized PNG logo over 2 MB" do
    user = User.create!(name: "Big Logo", email: "biglogo@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    card = user.visiting_cards.create!(business_name: "Big Logo Shop")

    card.logo.attach(
      io: StringIO.new("a" * (2.megabytes + 1)),
      filename: "huge.png",
      content_type: "image/png"
    )
    assert_not card.valid?
    assert card.errors[:logo].any?
  end

  test "theme library exposes 100+ unique themes preserving legacy presets" do
    assert_operator VisitingCardThemes.count, :>=, 100
    assert_equal VisitingCardThemes.count, VisitingCardThemes::IDS.uniq.size

    %w[slate emerald minimal].each do |legacy_id|
      assert VisitingCardThemes.valid?(legacy_id), "Expected legacy theme #{legacy_id} to exist"
    end

    %w[3d_interactive modern_professional creative_artistic industry_profession simple_traditional].each do |cat|
      assert_operator VisitingCardThemes.by_category(cat).size, :>=, 15, "Category #{cat} has too few themes"
    end

    user = User.create!(name: "Theme User", email: "theme@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    card = user.visiting_cards.build(business_name: "Holo Shop", theme_preset: "holo-prism")
    assert card.valid?
    assert_equal "Holo Prism 3D", card.theme_config[:name]
    assert_includes card.spec_summary, "Holo Prism 3D"

    card.theme_preset = "nonexistent-theme"
    assert_not card.valid?
    assert card.errors[:theme_preset].any?
  end

  test "visiting card logo_shape defaults to circle, persists valid values, and sanitizes invalid values" do
    user = User.create!(name: "Shape User", email: "shape@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    card = user.visiting_cards.create!(business_name: "Shape Studio")
    assert_equal "circle", card.logo_shape
    assert_equal "circle", card.safe_logo_shape
    assert_includes card.spec_summary, "Logo Shape: Circle"

    # Assigning logo_shape before feature_flags must not get overwritten
    card.assign_attributes(logo_shape: "rectangle", feature_flags: { "logo" => "1", "qr" => "1" })
    card.save!
    assert_equal "rectangle", card.reload.logo_shape
    assert_equal "rectangle", card.feature_flags["logo_shape"]

    card.update!(logo_shape: "triangle")
    assert_equal "circle", card.reload.logo_shape
  end

  test "initials extract first letter of each word for business and individual cards" do
    assert_equal "DMS", VisitingCard.extract_initials("Digital Marketing Solutions")
    assert_equal "MYK", VisitingCard.extract_initials("Mohammad Yasir Kotay")

    user = User.create!(name: "Yasir", email: "yasir@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    biz = user.visiting_cards.create!(
      card_type: "business",
      business_name: "Digital Marketing Solutions",
      full_name: "Mohammad Yasir Kotay"
    )
    assert_equal "DMS", biz.business_initials
    assert_equal "MYK", biz.profile_initials
    assert_equal "DMS", biz.initials
    assert_equal :initials, biz.resolved_logo_source
    assert_equal :hidden, biz.resolved_profile_source

    indiv = user.visiting_cards.create!(
      card_type: "individual",
      full_name: "Mohammad Yasir Kotay",
      profile_mode: "avatar",
      selected_avatar_id: "3d-biz-01",
      feature_flags: { "logo" => "0", "profile_picture" => "1" }
    )
    assert_equal "Mohammad Yasir Kotay", indiv.business_name
    assert_equal "MYK", indiv.profile_initials
    assert_equal :hidden, indiv.resolved_logo_source
    assert_equal :avatar, indiv.resolved_profile_source
    assert_equal "/avatars/3d-biz-01.svg", indiv.selected_avatar_url
  end

  test "avatar library exposes 100 local 2D and 3D avatars" do
    assert_equal 100, AvatarLibrary.count
    assert_equal 50, AvatarLibrary.by_dimension("2d").size
    assert_equal 50, AvatarLibrary.by_dimension("3d").size
    AvatarLibrary.all.each do |avatar|
      assert File.exist?(Rails.root.join("public", avatar[:url].sub(%r{\A/}, ""))), "Missing #{avatar[:url]}"
    end
  end

  test "social platforms registry and custom link validations" do
    %w[linkedin facebook instagram x youtube tiktok whatsapp telegram pinterest github behance dribbble threads website].each do |platform|
      assert SocialPlatforms.valid_platform?(platform), "Expected #{platform} in SocialPlatforms"
    end

    user = User.create!(name: "Social User", email: "social@example.com", password: "StrongPassword!1", password_confirmation: "StrongPassword!1")
    card = user.visiting_cards.create!(
      business_name: "Nova Labs",
      designation: "Founder",
      professional_title: "Product Architect",
      bio: "Building simple tools.",
      about_me: "10+ years crafting software.",
      languages: "English, Hindi",
      business_category: "Software Studio",
      business_website: "https://novalabs.example",
      established_year: 2020,
      business_hours: "Mon-Fri 10am-6pm",
      services: ["Web Apps", "Mobile UI", "Web Apps"],
      products: ["Slate Card", "QR Menu"],
      registration_number: "REG-12345",
      gst_number: "27aabcu9603r1zm",
      secondary_phone: "+91 98765 99999",
      secondary_email: "support@novalabs.example"
    )

    assert_equal ["Web Apps", "Mobile UI"], card.services_list
    assert_equal ["Slate Card", "QR Menu"], card.products_list
    assert_equal "27AABCU9603R1ZM", card.gst_number
    assert_includes card.to_vcard, "URL:https://novalabs.example"
    assert_includes card.to_vcard, "ROLE:Founder"

    bad_link = card.social_links.build(link_kind: :predefined, platform: "linkedin", url: "javascript:alert(1)")
    assert_not bad_link.valid?
    assert bad_link.errors[:url].any?

    good = card.social_links.create!(link_kind: :predefined, platform: "linkedin", url: "https://linkedin.com/in/nova")
    assert_equal "LinkedIn", good.display_label

    custom = card.social_links.create!(link_kind: :custom, label: "Order Menu", url: "https://menu.novalabs.example", icon_key: "bag")
    assert_equal "custom", custom.platform
    assert_equal "Order Menu", custom.display_label

    svg_link = card.social_links.build(link_kind: :custom, label: "Bad Icon", url: "https://bad.novalabs.example")
    svg_link.custom_icon.attach(io: StringIO.new("<svg></svg>"), filename: "bad.svg", content_type: "image/svg+xml")
    assert_not svg_link.valid?
    assert svg_link.errors[:custom_icon].any?
  end

  test "profession showcase themes register distinct layouts and detect all engineering streams" do
    showcase_ids = %w[
      aero-renewables medcare-pulse chalkboard-educator
      oxford-professor apex-closer boardroom-exec nexus-engineer
    ]
    layouts = showcase_ids.map do |id|
      assert VisitingCardThemes.valid?(id), "Expected showcase theme #{id}"
      cfg = VisitingCardThemes.find(id)
      assert VisitingCardThemes.showcase?(cfg), "Expected #{id} to be marked showcase"
      assert_equal "industry_profession", cfg[:category]
      cfg[:layout]
    end
    assert_equal 7, layouts.uniq.size
    assert_not VisitingCardThemes.showcase?("slate")

    stream_cases = {
      "software" => { professional_title: "Senior Full-Stack Software Developer", designation: "Staff Engineer" },
      "mechanical" => { professional_title: "Mechanical Engineer", services: ["SolidWorks CAD", "HVAC"] },
      "civil" => { professional_title: "Structural Civil Engineer", tagline: "Bridges & Infrastructure" },
      "electrical" => { professional_title: "Electrical Power Systems Engineer", business_category: "Substation Automation" },
      "electronics" => { professional_title: "Embedded Electronics & VLSI Engineer", services: ["PCB Design"] },
      "chemical" => { professional_title: "Chemical Process Engineer", business_category: "Petrochemical Refinery" },
      "automotive" => { professional_title: "Automotive Powertrain Engineer", tagline: "Electric Vehicle Systems" },
      "aerospace" => { professional_title: "Aerospace Avionics Engineer", bio: "Satellite propulsion systems" },
      "general" => { professional_title: "Design Engineer", designation: "Lead Specialist" }
    }

    stream_cases.each do |expected, attrs|
      card = VisitingCard.new({ business_name: "Test Eng" }.merge(attrs))
      assert_equal expected, VisitingCardThemes.detect_engineering_stream(card), "Failed for #{expected}: #{attrs.inspect}"
    end
  end

  test "sports broadcast theme registers cleanly and detects all sports disciplines" do
    assert VisitingCardThemes.valid?("sports-broadcast")
    cfg = VisitingCardThemes.find("sports-broadcast")
    assert VisitingCardThemes.showcase?(cfg)
    assert_equal "showcase_sports", cfg[:layout]
    assert_equal "industry_profession", cfg[:category]
    assert_equal 114, VisitingCardThemes.count

    sport_cases = {
      "cricket" => { designation: "Cricket Coach", tagline: "Batting & Bowling Academy" },
      "football" => { professional_title: "Professional Footballer", designation: "Striker" },
      "basketball" => { professional_title: "Basketball Trainer" },
      "tennis" => { designation: "Tennis Pro", services: ["Private Lessons"] },
      "badminton" => { business_category: "Badminton Academy" },
      "physiotherapy" => { designation: "Sports Physiotherapist", bio: "Injury recovery and rehab" },
      "fitness" => { business_category: "Gym Instructor", tagline: "Strength & Conditioning" },
      "athletics" => { designation: "Track Athlete", bio: "Marathon runner" },
      "coaching" => { designation: "Head Coach", business_category: "Sports Academy" },
      "management" => { designation: "Sports Manager", tagline: "Tournament Event Organizer" },
      "general" => { business_name: "Victory Arena" }
    }

    sport_cases.each do |expected, attrs|
      card = VisitingCard.new({ business_name: "Test Sports" }.merge(attrs))
      assert_equal expected, VisitingCardThemes.detect_sports_discipline(card), "Failed for #{expected}: #{attrs.inspect}"
    end
  end

  test "royal king neon theme registers cleanly as showcase theme" do
    assert VisitingCardThemes.valid?("royal-king-neon")
    cfg = VisitingCardThemes.find("royal-king-neon")
    assert VisitingCardThemes.showcase?(cfg)
    assert_equal "showcase_royal_king", cfg[:layout]
    assert_equal "industry_profession", cfg[:category]
    assert_equal "#07150D", cfg[:primary]
    assert_equal "#39FF14", cfg[:accent]
    assert_equal "#8B1E32", cfg[:secondary]
  end
end
