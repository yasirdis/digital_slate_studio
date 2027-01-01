module ApplicationHelper
  # Renders a crisp, recognizable brand or custom icon SVG safely (no raw / html_safe).
  def social_platform_icon(platform:, icon_key: nil, size: 18, css_class: "ds-social-svg")
    spec = SocialPlatforms.icon_for(platform: platform, icon_key: icon_key)
    path_attrs = if spec[:stroke]
      {
        d: spec[:path],
        fill: "none",
        stroke: "currentColor",
        "stroke-width": 2,
        "stroke-linecap": "round",
        "stroke-linejoin": "round"
      }
    else
      { d: spec[:path], fill: "currentColor" }
    end

    tag.svg(
      tag.path(**path_attrs),
      viewBox: "0 0 24 24",
      width: size,
      height: size,
      class: css_class,
      "aria-hidden": "true",
      focusable: "false",
      xmlns: "http://www.w3.org/2000/svg"
    )
  end

  AUTHENTICATED_SHELL_CONTROLLERS = %w[dashboard visiting_cards catalogs catalog_products catalog_services settings].freeze

  # Determines whether the current view should render inside the shared
  # authenticated dashboard shell (left sidebar + top bar).
  # Public pages (landing, products, login, signup, /c/:slug, logged-out /themes)
  # stay cleanly isolated on the public layout.
  def use_authenticated_shell?
    return false unless logged_in?
    return false if content_for?(:force_public_layout)

    content_for?(:use_app_shell) || AUTHENTICATED_SHELL_CONTROLLERS.include?(controller_name)
  end

  # Highlights the active sidebar menu item consistently across all authenticated pages.
  def db_nav_active_key
    case controller_name
    when "dashboard"
      :dashboard
    when "settings"
      :settings
    when "visiting_cards"
      action_name == "themes" ? :themes : :visiting_cards
    when "catalogs", "catalog_products", "catalog_services"
      :catalogs
    else
      nil
    end
  end

  # Clean contextual title displayed in the shared authenticated top bar.
  def db_workspace_title
    return content_for(:workspace_title) if content_for?(:workspace_title)

    case controller_name
    when "dashboard"
      "Dashboard"
    when "settings"
      "Account Settings"
    when "visiting_cards"
      case action_name
      when "index" then "My Visiting Cards"
      when "new", "create" then "New Visiting Card"
      when "edit", "update" then "Card Editor"
      when "preview" then "Card Preview"
      when "renew" then "Renewal & Payment"
      when "themes" then "Themes"
      else "My Visiting Cards"
      end
    when "catalogs"
      case action_name
      when "index" then "My Catalogs"
      when "new", "create" then "New Digital Catalog"
      when "show" then "Catalog Manager"
      when "edit", "update" then "Catalog Studio"
      when "preview" then "Catalog Preview"
      when "plan" then "Catalog Plans & Billing"
      when "themes" then "Catalog Themes"
      else "My Catalogs"
      end
    when "catalog_products"
      action_name.in?(%w[new create]) ? "Add Product" : "Edit Product"
    when "catalog_services"
      action_name.in?(%w[new create]) ? "Add Service" : "Edit Service"
    else
      "DigitalSlate Workspace"
    end
  end

  # Consistent Visiting Cards badge count in the sidebar without altering controllers.
  def db_visiting_cards_count
    return @visiting_cards_count.to_i if defined?(@visiting_cards_count) && !@visiting_cards_count.nil?
    return @visiting_cards.size if defined?(@visiting_cards) && @visiting_cards.respond_to?(:size)
    return 0 unless logged_in?

    @db_sidebar_cards_count ||= current_user.visiting_cards.not_archived.count
  end

  def db_catalogs_count
    return @catalogs_count.to_i if defined?(@catalogs_count) && !@catalogs_count.nil?
    return @catalogs.size if defined?(@catalogs) && @catalogs.respond_to?(:size)
    return 0 unless logged_in?

    @db_sidebar_catalogs_count ||= current_user.catalogs.not_archived.count
  end

  # Renders a crisp vector icon for a DigitalSlate platform product card safely.
  def platform_product_icon(icon_key, size: 22, css_class: "ds-product-svg")
    paths = PlatformProducts.icon_paths(icon_key).map do |d|
      tag.path(
        d: d,
        fill: "none",
        stroke: "currentColor",
        "stroke-width": 1.9,
        "stroke-linecap": "round",
        "stroke-linejoin": "round"
      )
    end

    tag.svg(
      safe_join(paths),
      viewBox: "0 0 24 24",
      width: size,
      height: size,
      class: css_class,
      "aria-hidden": "true",
      focusable: "false",
      xmlns: "http://www.w3.org/2000/svg"
    )
  end
end
