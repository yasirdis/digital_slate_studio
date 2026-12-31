require "test_helper"

class AuthenticatedShellTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Shell Tester",
      email: "shell.tester@example.com",
      phone: "+91 98765 12345",
      password: "StrongPassword!1",
      password_confirmation: "StrongPassword!1"
    )
    @card = @user.visiting_cards.create!(
      business_name: "Shell Studio",
      tagline: "Consistent Design",
      phone: "+91 98765 12345",
      status: :active,
      expires_at: 30.days.from_now
    )
  end

  test "all authenticated pages share the dashboard sidebar shell with proper active highlights" do
    post login_path, params: { identifier: @user.email, password: "StrongPassword!1" }
    assert_redirected_to dashboard_path

    pages = [
      { path: dashboard_path, active_label: "Dashboard" },
      { path: visiting_cards_path, active_label: "My Visiting Cards" },
      { path: new_visiting_card_path, active_label: "My Visiting Cards" },
      { path: edit_visiting_card_path(@card), active_label: "My Visiting Cards" },
      { path: preview_visiting_card_path(@card), active_label: "My Visiting Cards" },
      { path: renew_visiting_card_path(@card), active_label: "My Visiting Cards" },
      { path: themes_path, active_label: "Themes" },
      { path: settings_path, active_label: "Settings" }
    ]

    pages.each do |entry|
      get entry[:path]
      assert_response :success, "Expected #{entry[:path]} to render"
      assert_includes response.body, "data-db-shell", "Missing shared shell on #{entry[:path]}"
      assert_includes response.body, "ds-body-db", "Missing ds-body-db body class on #{entry[:path]}"
      assert_includes response.body, "Need Help?", "Missing sidebar help card on #{entry[:path]}"
      assert_includes response.body, "Account menu", "Missing topbar profile menu on #{entry[:path]}"
      assert_match(/aria-current="page"[^>]*>.*?#{Regexp.escape(entry[:active_label])}/m, response.body,
                   "Expected '#{entry[:active_label]}' highlighted as active on #{entry[:path]}")
      assert_not_includes response.body, "onclick="
    end

    # Preview-Only constraint must remain intact inside the shared shell
    get preview_visiting_card_path(@card)
    assert_not_includes response.body, "Open Editor"
    assert_not_includes response.body, "Open Card Editor"
  end

  test "public pages stay separate from the authenticated sidebar shell" do
    public_pages = [
      root_path,
      product_path("digital-visiting-cards"),
      login_path,
      signup_path,
      themes_path,
      public_card_path(@card.slug)
    ]

    public_pages.each do |url|
      get url
      assert_response :success, "Expected public page #{url} to render"
      assert_not_includes response.body, "data-db-shell", "Authenticated shell leaked onto public page #{url}"
    end

    # Even when logged in, landing, product pages, and public /c/:slug remain public layout
    post login_path, params: { identifier: @user.email, password: "StrongPassword!1" }
    [ root_path, product_path("digital-visiting-cards"), public_card_path(@card.slug) ].each do |url|
      get url
      assert_response :success
      assert_not_includes response.body, "data-db-shell", "Authenticated shell leaked onto #{url} while signed in"
    end
  end
end
