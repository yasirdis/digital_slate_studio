class Catalog < ApplicationRecord
  HEX_COLOR_REGEX = /\A#[0-9A-Fa-f]{6}\z/
  SLUG_REGEX = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
  ALLOWED_IMAGE_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_IMAGE_SIZE = 2.megabytes
  MAX_GALLERY_IMAGES = 12

  IMAGE_SLOTS = %w[logo banner gallery product service].freeze
  IMAGE_FITS = {
    "cover" => "Cover (Fill & Crop)",
    "contain" => "Contain (Fit Whole)",
    "fill" => "Fill (Stretch)"
  }.freeze
  IMAGE_ASPECTS = {
    "auto" => "Auto / Original",
    "1/1" => "1:1 Square",
    "4/3" => "4:3 Standard",
    "16/9" => "16:9 Wide",
    "3/2" => "3:2 Landscape",
    "3/4" => "3:4 Portrait",
    "2/1" => "2:1 Banner"
  }.freeze
  IMAGE_POS_X = { "left" => "Left", "center" => "Center", "right" => "Right" }.freeze
  IMAGE_POS_Y = { "top" => "Top", "center" => "Center", "bottom" => "Bottom" }.freeze
  DEFAULT_IMAGE_SETTINGS = {
    "logo" => { "fit" => "contain", "pos_x" => "center", "pos_y" => "center", "aspect" => "1/1", "width_pct" => 100, "height_px" => 0, "zoom" => 100 },
    "banner" => { "fit" => "cover", "pos_x" => "center", "pos_y" => "center", "aspect" => "16/9", "width_pct" => 100, "height_px" => 0, "zoom" => 100 },
    "gallery" => { "fit" => "cover", "pos_x" => "center", "pos_y" => "center", "aspect" => "4/3", "width_pct" => 100, "height_px" => 0, "zoom" => 100 },
    "product" => { "fit" => "cover", "pos_x" => "center", "pos_y" => "center", "aspect" => "4/3", "width_pct" => 100, "height_px" => 0, "zoom" => 100 },
    "service" => { "fit" => "cover", "pos_x" => "center", "pos_y" => "center", "aspect" => "4/3", "width_pct" => 100, "height_px" => 0, "zoom" => 100 }
  }.freeze

  ALLOWED_SOCIAL_KEYS = %w[instagram facebook linkedin youtube x whatsapp telegram pinterest website].freeze

  DEFAULT_VISIBILITY_FLAGS = {
    "logo" => true,
    "banner" => true,
    "business_category" => true,
    "tagline" => true,
    "short_intro" => true,
    "detailed_description" => true,
    "mission_vision" => true,
    "objectives" => true,
    "established_year" => true,
    "products_section" => true,
    "product_prices" => true,
    "product_descriptions" => true,
    "product_specs" => true,
    "product_features" => true,
    "product_sku" => true,
    "product_brand" => true,
    "product_availability" => true,
    "product_additional_info" => true,
    "services_section" => true,
    "service_prices" => true,
    "service_duration" => true,
    "service_features" => true,
    "about_section" => true,
    "gallery_section" => true,
    "contact_section" => true,
    "address" => true,
    "maps_url" => true,
    "phone" => true,
    "whatsapp" => true,
    "email" => true,
    "website" => true,
    "business_hours" => true,
    "social_links" => true,
    "qr_section" => true,
    "navigation" => true,
    "footer" => true
  }.freeze

  VISIBILITY_GROUPS = {
    "Business Profile" => {
      "logo" => "Company Logo",
      "banner" => "Cover / Banner Image",
      "business_category" => "Business Category",
      "tagline" => "Tagline",
      "short_intro" => "Business Introduction",
      "detailed_description" => "Detailed Description",
      "mission_vision" => "Mission & Vision",
      "objectives" => "Business Objectives",
      "established_year" => "Established Year"
    },
    "Sections & Navigation" => {
      "navigation" => "Top Navigation Menu",
      "products_section" => "Products Section",
      "services_section" => "Services Section",
      "about_section" => "About Section",
      "gallery_section" => "Photo Gallery Section",
      "contact_section" => "Contact Section",
      "qr_section" => "QR Code & Share Strip",
      "footer" => "Footer"
    },
    "Product Fields" => {
      "product_prices" => "Product Prices & Discounts",
      "product_descriptions" => "Product Descriptions",
      "product_specs" => "Product Specifications",
      "product_features" => "Product Features",
      "product_sku" => "SKU / Product Code",
      "product_brand" => "Brand Name",
      "product_availability" => "Availability Badge",
      "product_additional_info" => "Additional Information"
    },
    "Service Fields" => {
      "service_prices" => "Service Pricing",
      "service_duration" => "Service Duration",
      "service_features" => "Service Features & Benefits"
    },
    "Contact & Social" => {
      "address" => "Business Address",
      "maps_url" => "Google Maps Link",
      "phone" => "Phone Number",
      "whatsapp" => "WhatsApp Button",
      "email" => "Email Address",
      "website" => "Website Link",
      "business_hours" => "Operating Hours",
      "social_links" => "Social Media Links"
    }
  }.freeze

  belongs_to :user
  has_many :catalog_products, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :catalog
  has_many :catalog_services, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :catalog
  has_many :payments, as: :payable, dependent: :restrict_with_exception

  has_one_attached :logo
  has_one_attached :banner
  has_one_attached :background_image
  has_many_attached :gallery_images

  enum :status, { draft: 0, active: 1, expired: 2, archived: 3 }, default: :draft

  scope :not_archived, -> { where(archived_at: nil).where.not(status: :archived) }
  scope :publicly_visible, -> { not_archived.where(status: :active).where("expires_at IS NULL OR expires_at > ?", Time.current) }

  before_validation :assign_defaults
  before_validation :sanitize_social_links
  before_validation :sanitize_customization
  before_validation :generate_unique_slug, if: -> { slug.blank? && business_name.present? }

  normalizes :business_name, with: ->(v) { v.to_s.strip }
  normalizes :tagline, with: ->(v) { v.to_s.strip.presence }
  normalizes :slug, with: ->(v) { v.to_s.strip.downcase }
  normalizes :business_category, with: ->(v) { v.to_s.strip.presence }
  normalizes :phone, with: ->(v) { v.to_s.strip.presence }
  normalizes :whatsapp, with: ->(v) { v.to_s.gsub(/\D/, "").presence }
  normalizes :email, with: ->(v) { v.to_s.strip.downcase.presence }
  normalizes :website, with: ->(v) { v.to_s.strip.presence }
  normalizes :maps_url, with: ->(v) { v.to_s.strip.presence }
  normalizes :business_hours, with: ->(v) { v.to_s.strip.presence }

  validates :business_name, presence: true, length: { maximum: 140 }
  validates :tagline, length: { maximum: 180 }, allow_blank: true
  validates :slug, presence: true,
                   uniqueness: { case_sensitive: false },
                   format: { with: SLUG_REGEX, message: "may only contain lowercase letters, numbers, and hyphens" },
                   length: { maximum: 80 }
  validates :business_category, length: { maximum: 100 }, allow_blank: true
  validates :short_intro, length: { maximum: 600 }, allow_blank: true
  validates :detailed_description, length: { maximum: 4000 }, allow_blank: true
  validates :mission_vision, length: { maximum: 1500 }, allow_blank: true
  validates :objectives, length: { maximum: 1500 }, allow_blank: true
  validates :established_year,
            numericality: { only_integer: true, greater_than_or_equal_to: 1800, less_than_or_equal_to: ->(_) { Time.current.year + 1 } },
            allow_nil: true
  validates :address, length: { maximum: 400 }, allow_blank: true
  validates :phone, length: { maximum: 24 }, allow_blank: true
  validates :whatsapp, format: { with: /\A\d{8,15}\z/, message: "must contain 8 to 15 digits" }, allow_blank: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :business_hours, length: { maximum: 240 }, allow_blank: true
  validates :theme_preset, inclusion: { in: CatalogThemes::IDS }
  validates :plan_key, inclusion: { in: CatalogPlans::ORDER }

  validate :validate_maps_url_scheme
  validate :validate_website_scheme
  validate :validate_social_link_schemes
  validate :validate_image_attachments

  def theme_config
    CatalogThemes.find(theme_preset)
  end

  def plan_config
    CatalogPlans.find(plan_key)
  end

  def product_limit
    CatalogPlans.product_limit_for(plan_key)
  end

  def service_limit
    CatalogPlans.service_limit_for(plan_key)
  end

  def active_products_count
    catalog_products.not_archived.count
  end

  def active_services_count
    catalog_services.not_archived.count
  end

  def remaining_product_slots
    if CatalogPlans::COUNTING_MODE == :combined
      [product_limit - (active_products_count + active_services_count), 0].max
    else
      [product_limit - active_products_count, 0].max
    end
  end

  def remaining_service_slots
    return Float::INFINITY if CatalogPlans::COUNTING_MODE == :products_only

    if CatalogPlans::COUNTING_MODE == :combined
      [service_limit - (active_products_count + active_services_count), 0].max
    else
      [service_limit - active_services_count, 0].max
    end
  end

  def can_add_product?
    CatalogPlans.can_add_product?(
      plan_key: plan_key,
      current_products_count: active_products_count,
      current_services_count: active_services_count
    )
  end

  def can_add_service?
    CatalogPlans.can_add_service?(
      plan_key: plan_key,
      current_services_count: active_services_count,
      current_products_count: active_products_count
    )
  end

  def public_products
    catalog_products.publicly_visible
  end

  def public_services
    catalog_services.publicly_visible
  end

  def show_flag?(key)
    flags = DEFAULT_VISIBILITY_FLAGS.merge(visibility_flags.is_a?(Hash) ? visibility_flags : {})
    ActiveModel::Type::Boolean.new.cast(flags[key.to_s])
  end

  def effective_customization
    CatalogThemes.default_customization_for(theme_preset).merge(sanitized_customization_hash)
  end

  def image_setting(slot)
    key = slot.to_s
    defaults = DEFAULT_IMAGE_SETTINGS[key] || DEFAULT_IMAGE_SETTINGS["product"]
    stored = effective_customization["image_settings"]
    slot_vals = stored.is_a?(Hash) && stored[key].is_a?(Hash) ? stored[key] : {}
    defaults.merge(slot_vals)
  end

  def section_order
    raw = Array(effective_customization["section_order"]).map(&:to_s)
    ordered = raw.select { |k| CatalogThemes::SECTION_KEYS.include?(k) }.uniq
    ordered + (CatalogThemes::SECTION_KEYS - ordered)
  end

  def apply_theme_defaults!(new_theme_id)
    return false unless CatalogThemes.valid?(new_theme_id)

    preserved_images = effective_customization["image_settings"]
    next_cust = CatalogThemes.default_customization_for(new_theme_id)
    next_cust["image_settings"] = preserved_images if preserved_images.present?

    update!(
      theme_preset: new_theme_id.to_s,
      customization: next_cust
    )
  end

  def price_paise
    CatalogPlans.price_paise_for(plan_key)
  end

  def live?
    active? && archived_at.nil? && (expires_at.nil? || expires_at.future?)
  end

  def days_remaining
    return nil if expires_at.nil?
    return 0 if expires_at.past?

    ((expires_at - Time.current) / 1.day).ceil
  end

  def extend_validity!(days: nil)
    if days.present? && days.to_i > 0
      base_time = (expires_at.present? && expires_at.future?) ? expires_at : Time.current
      update!(status: :active, expires_at: base_time + days.to_i.days)
    else
      update!(status: :active, expires_at: nil)
    end
  end

  def apply_paid_plan!(new_plan_key, period_days: nil)
    return false unless CatalogPlans.valid?(new_plan_key)

    attrs = { plan_key: new_plan_key.to_s, status: :active }
    if period_days.present? && period_days.to_i > 0
      base_time = (expires_at.present? && expires_at.future?) ? expires_at : Time.current
      attrs[:expires_at] = base_time + period_days.to_i.days
    end
    update!(attrs)
  end

  def archive!
    update!(status: :archived, archived_at: Time.current)
  end

  def safe_maps_url
    safe_http_url(maps_url)
  end

  def safe_website
    safe_http_url(website)
  end

  def active_social_links
    return {} unless social_links.is_a?(Hash)

    social_links.each_with_object({}) do |(k, v), acc|
      key = k.to_s.downcase
      next unless ALLOWED_SOCIAL_KEYS.include?(key)

      safe = safe_http_url(v.to_s.strip)
      acc[key] = safe if safe.present?
    end
  end

  def initials
    VisitingCard.extract_initials(business_name, fallback: "DS")
  end

  def has_intro_content?
    (show_flag?("short_intro") && short_intro.present?) ||
      (show_flag?("established_year") && established_year.present?) ||
      (show_flag?("business_category") && business_category.present?)
  end

  def has_about_content?
    (show_flag?("detailed_description") && detailed_description.present?) ||
      (show_flag?("mission_vision") && mission_vision.present?) ||
      (show_flag?("objectives") && objectives.present?)
  end

  def has_contact_content?
    (show_flag?("address") && address.present?) ||
      (show_flag?("maps_url") && safe_maps_url.present?) ||
      (show_flag?("phone") && phone.present?) ||
      (show_flag?("whatsapp") && whatsapp.present?) ||
      (show_flag?("email") && email.present?) ||
      (show_flag?("website") && safe_website.present?) ||
      (show_flag?("business_hours") && business_hours.present?) ||
      (show_flag?("social_links") && active_social_links.any?)
  end

  def seo_title
    "#{business_name} — Digital Catalog | DigitalSlate"
  end

  def seo_description
    raw = short_intro.presence || tagline.presence || detailed_description.presence || "Explore products and services from #{business_name}."
    raw.to_s.squish.first(158)
  end

  # Generates safe inline CSS custom property declarations from sanitized customization values.
  def inline_style_vars
    c = effective_customization
    grad_css = CatalogThemes.gradient_css(c["gradient"])
    spacing_pad = CatalogThemes::SPACING_SCALES.dig(c["spacing"].to_s, :pad) || "48px"
    font_size_base = CatalogThemes::FONT_SIZE_SCALES.dig(c["font_size"].to_s, :base) || "15px"

    vars = [
      "--cat-primary: #{c['primary_color']}",
      "--cat-accent: #{c['accent_color']}",
      "--cat-bg: #{c['bg_color']}",
      "--cat-surface: #{c['surface_color']}",
      "--cat-alt-bg: #{c['section_alt_bg']}",
      "--cat-text: #{c['text_color']}",
      "--cat-heading: #{c['heading_color']}",
      "--cat-btn: #{c['button_color']}",
      "--cat-border: #{c['border_color']}",
      "--cat-heading-font: #{CatalogThemes.font_css(c['heading_font'])}",
      "--cat-body-font: #{CatalogThemes.font_css(c['body_font'], fallback: 'inter')}",
      "--cat-font-size: #{font_size_base}",
      "--cat-heading-weight: #{c['heading_weight']}",
      "--cat-radius: #{c['border_radius'].to_i}px",
      "--cat-cols: #{c['grid_columns'].to_i}",
      "--cat-space: #{spacing_pad}",
      "--cat-gradient: #{grad_css}",
      "--cat-bg-pos: #{c['bg_position']}",
      "--cat-bg-size: #{c['bg_size']}",
      "--cat-bg-attach: #{c['bg_attachment']}",
      "--cat-overlay: #{(c['bg_overlay_opacity'].to_i.clamp(0, 85) / 100.0).round(2)}"
    ]

    IMAGE_SLOTS.each do |slot|
      s = image_setting(slot)
      h_val = s["height_px"].to_i
      vars << "--cat-#{slot}-fit: #{s['fit']}"
      vars << "--cat-#{slot}-pos: #{s['pos_x']} #{s['pos_y']}"
      vars << "--cat-#{slot}-aspect: #{s['aspect'] == 'auto' ? 'auto' : s['aspect'].gsub('/', ' / ')}"
      vars << "--cat-#{slot}-w: #{s['width_pct'].to_i.clamp(30, 100)}%"
      vars << "--cat-#{slot}-h: #{h_val > 0 ? "#{h_val.clamp(40, 640)}px" : 'auto'}"
      vars << "--cat-#{slot}-zoom: #{(s['zoom'].to_i.clamp(100, 250) / 100.0).round(2)}"
    end

    vars.join("; ")
  end

  private

  def assign_defaults
    self.theme_preset = "corporate-business" unless CatalogThemes.valid?(theme_preset)
    self.plan_key = CatalogPlans::DEFAULT_PLAN_KEY unless CatalogPlans.valid?(plan_key)

    raw_flags = visibility_flags.is_a?(Hash) ? visibility_flags : {}
    sanitized_flags = {}
    DEFAULT_VISIBILITY_FLAGS.each do |key, default_val|
      sanitized_flags[key] = raw_flags.key?(key) ? ActiveModel::Type::Boolean.new.cast(raw_flags[key]) : default_val
    end
    self.visibility_flags = sanitized_flags
  end

  def sanitize_social_links
    raw = social_links.is_a?(Hash) ? social_links : {}
    cleaned = {}
    ALLOWED_SOCIAL_KEYS.each do |key|
      val = raw[key].to_s.strip
      cleaned[key] = val if val.present?
    end
    self.social_links = cleaned
  end

  def sanitize_customization
    self.customization = CatalogThemes.default_customization_for(theme_preset).merge(sanitized_customization_hash)
  end

  def sanitized_customization_hash
    raw = customization.is_a?(Hash) ? customization : {}
    clean = {}

    %w[bg_color surface_color section_alt_bg text_color heading_color button_color border_color primary_color accent_color].each do |color_key|
      val = raw[color_key].to_s.strip.upcase
      clean[color_key] = val if HEX_COLOR_REGEX.match?(val)
    end

    clean["heading_font"] = raw["heading_font"].to_s if CatalogThemes::FONT_OPTIONS.key?(raw["heading_font"].to_s)
    clean["body_font"] = raw["body_font"].to_s if CatalogThemes::FONT_OPTIONS.key?(raw["body_font"].to_s)
    clean["font_size"] = raw["font_size"].to_s if CatalogThemes::FONT_SIZE_SCALES.key?(raw["font_size"].to_s)
    clean["heading_weight"] = raw["heading_weight"].to_s if CatalogThemes::FONT_WEIGHT_OPTIONS.key?(raw["heading_weight"].to_s)
    clean["product_view"] = raw["product_view"].to_s if CatalogThemes::PRODUCT_VIEW_MODES.key?(raw["product_view"].to_s)
    clean["service_view"] = raw["service_view"].to_s if CatalogThemes::PRODUCT_VIEW_MODES.key?(raw["service_view"].to_s)
    clean["card_style"] = raw["card_style"].to_s if CatalogThemes::CARD_STYLES.key?(raw["card_style"].to_s)
    clean["header_style"] = raw["header_style"].to_s if CatalogThemes::HEADER_STYLES.key?(raw["header_style"].to_s)
    clean["footer_style"] = raw["footer_style"].to_s if CatalogThemes::FOOTER_STYLES.key?(raw["footer_style"].to_s)
    clean["spacing"] = raw["spacing"].to_s if CatalogThemes::SPACING_SCALES.key?(raw["spacing"].to_s)
    clean["gradient"] = raw["gradient"].to_s if CatalogThemes::GRADIENT_PRESETS.key?(raw["gradient"].to_s)
    clean["bg_position"] = raw["bg_position"].to_s if CatalogThemes::BACKGROUND_POSITIONS.key?(raw["bg_position"].to_s)
    clean["bg_size"] = raw["bg_size"].to_s if CatalogThemes::BACKGROUND_SIZES.key?(raw["bg_size"].to_s)
    clean["bg_attachment"] = raw["bg_attachment"].to_s if CatalogThemes::BACKGROUND_ATTACHMENTS.key?(raw["bg_attachment"].to_s)

    if raw.key?("border_radius") && raw["border_radius"].to_s.present?
      clean["border_radius"] = raw["border_radius"].to_i.clamp(0, 32)
    end
    if raw.key?("grid_columns") && raw["grid_columns"].to_s.present?
      clean["grid_columns"] = raw["grid_columns"].to_i.clamp(1, 4)
    end
    if raw.key?("bg_overlay_opacity") && raw["bg_overlay_opacity"].to_s.present?
      clean["bg_overlay_opacity"] = raw["bg_overlay_opacity"].to_i.clamp(0, 85)
    end

    if raw["section_order"].present?
      arr = raw["section_order"].is_a?(String) ? raw["section_order"].split(",") : Array(raw["section_order"])
      ordered = arr.map { |s| s.to_s.strip }.select { |s| CatalogThemes::SECTION_KEYS.include?(s) }.uniq
      clean["section_order"] = ordered + (CatalogThemes::SECTION_KEYS - ordered) if ordered.any?
    end

    if raw["image_settings"].is_a?(Hash)
      clean_imgs = {}
      IMAGE_SLOTS.each do |slot|
        entry = raw["image_settings"][slot]
        next unless entry.is_a?(Hash)

        defaults = DEFAULT_IMAGE_SETTINGS[slot]
        slot_clean = defaults.dup
        slot_clean["fit"] = entry["fit"].to_s if IMAGE_FITS.key?(entry["fit"].to_s)
        slot_clean["pos_x"] = entry["pos_x"].to_s if IMAGE_POS_X.key?(entry["pos_x"].to_s)
        slot_clean["pos_y"] = entry["pos_y"].to_s if IMAGE_POS_Y.key?(entry["pos_y"].to_s)
        slot_clean["aspect"] = entry["aspect"].to_s if IMAGE_ASPECTS.key?(entry["aspect"].to_s)
        slot_clean["width_pct"] = entry["width_pct"].to_i.clamp(30, 100) if entry["width_pct"].present?
        slot_clean["height_px"] = entry["height_px"].to_i == 0 ? 0 : entry["height_px"].to_i.clamp(40, 640) if entry.key?("height_px")
        slot_clean["zoom"] = entry["zoom"].to_i.clamp(100, 250) if entry["zoom"].present?
        clean_imgs[slot] = slot_clean
      end
      clean["image_settings"] = clean_imgs if clean_imgs.any?
    end

    clean
  end

  def generate_unique_slug
    base = business_name.to_s.parameterize.presence || "catalog"
    candidate = base.first(70)
    counter = 2
    while self.class.where(slug: candidate).where.not(id: id).exists?
      candidate = "#{base.first(62)}-#{counter}"
      counter += 1
    end
    self.slug = candidate
  end

  def safe_http_url(raw_url)
    return nil if raw_url.blank?

    uri = URI.parse(raw_url)
    return raw_url if (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?

    nil
  rescue URI::InvalidURIError
    nil
  end

  def validate_maps_url_scheme
    return if maps_url.blank?
    return if safe_http_url(maps_url).present?

    errors.add(:maps_url, "must start with http:// or https://")
  end

  def validate_website_scheme
    return if website.blank?
    return if safe_http_url(website).present?

    errors.add(:website, "must start with http:// or https://")
  end

  def validate_social_link_schemes
    return unless social_links.is_a?(Hash)

    social_links.each do |platform, url|
      next if url.blank?
      next if safe_http_url(url).present?

      errors.add(:social_links, "#{platform.to_s.titleize} URL must start with http:// or https://")
    end
  end

  def validate_image_attachments
    %i[logo banner background_image].each do |attr|
      att = public_send(attr)
      next unless att.attached?

      unless ALLOWED_IMAGE_TYPES.include?(att.content_type)
        errors.add(attr, "must be a PNG, JPG, or WebP image (SVG is not allowed)")
      end
      if att.byte_size > MAX_IMAGE_SIZE
        errors.add(attr, "must be 2 MB or smaller")
      end
    end

    if gallery_images.attached?
      if gallery_images.attachments.size > MAX_GALLERY_IMAGES
        errors.add(:gallery_images, "can include at most #{MAX_GALLERY_IMAGES} images")
      end
      gallery_images.each do |img|
        unless ALLOWED_IMAGE_TYPES.include?(img.content_type)
          errors.add(:gallery_images, "must be PNG, JPG, or WebP images only (SVG is not allowed)")
        end
        if img.byte_size > MAX_IMAGE_SIZE
          errors.add(:gallery_images, "must each be 2 MB or smaller")
        end
      end
    end
  end
end
