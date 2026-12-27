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
end
