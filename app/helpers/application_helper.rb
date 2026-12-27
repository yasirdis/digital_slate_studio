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
