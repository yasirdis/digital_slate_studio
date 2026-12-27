class VisitingCard < ApplicationRecord
  HEX_COLOR_REGEX = /\A#[0-9A-Fa-f]{6}\z/
  SLUG_REGEX = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
  ALLOWED_LOGO_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_LOGO_SIZE = 2.megabytes
  LOGO_SHAPES = {
    "circle" => "Circle",
    "square" => "Square",
    "rectangle" => "Rectangle"
  }.freeze
  DEFAULT_LOGO_SHAPE = "circle"
  CARD_TYPES = {
    "business" => "Business Card",
    "individual" => "Individual Card"
  }.freeze
  DEFAULT_CARD_TYPE = "business"
  PROFILE_MODES = {
    "initials" => "Use Initials",
    "upload" => "Upload Custom Image",
    "avatar" => "Select Avatar"
  }.freeze
  DEFAULT_PROFILE_MODE = "initials"
  MONTHLY_PRICE_PAISE = 2000
  MONTHLY_PRICE_DISPLAY = "₹20/mo"

  THEME_PRESETS = VisitingCardThemes::BY_ID.transform_values do |theme|
    { label: theme[:name], primary: theme[:primary], accent: theme[:accent], secondary: theme[:secondary], category: theme[:category] }
  end.freeze

  # Original 3 quick presets kept for backward compatibility in tests/UI references.
  LEGACY_THEME_PRESETS = %w[slate emerald minimal].freeze

  DEFAULT_FEATURE_FLAGS = {
    "logo" => true,
    "profile_picture" => false,
    "professional_information" => true,
    "bio" => true,
    "about_me" => true,
    "languages" => true,
    "business_description" => true,
    "business_category" => true,
    "business_website" => true,
    "established_year" => true,
    "business_hours" => true,
    "services" => true,
    "products" => true,
    "registration_details" => true,
    "secondary_phone" => true,
    "secondary_email" => true,
    "social_links" => true,
    "fixed_bottom_social_bar" => false,
    "colors" => true,
    "call" => true,
    "email" => true,
    "maps" => true,
    "vcf" => true,
    "qr" => true,
    "footer" => true
  }.freeze

  FEATURE_LABELS = {
    "logo" => "Business Logo / Mark",
    "profile_picture" => "Profile Picture / Avatar",
    "professional_information" => "Designation & Title",
    "bio" => "Short Bio",
    "about_me" => "About Me",
    "languages" => "Languages",
    "business_description" => "Business Description",
    "business_category" => "Business Category",
    "business_website" => "Business Website",
    "established_year" => "Established Year",
    "business_hours" => "Business Hours",
    "services" => "Services List",
    "products" => "Products List",
    "registration_details" => "Registration & GST Details",
    "secondary_phone" => "Secondary Phone",
    "secondary_email" => "Secondary Email",
    "social_links" => "Social Media & Custom Links",
    "fixed_bottom_social_bar" => "Fixed Bottom Social Bar (Max 4)",
    "colors" => "Custom Brand Colors",
    "call" => "Call & WhatsApp",
    "email" => "Email Button",
    "maps" => "Google Maps Link",
    "vcf" => "Save Contact (.vcf)",
    "qr" => "Shareable QR Code",
    "footer" => "Viral Footer Badge"
  }.freeze

  MAX_LIST_ITEMS = 30
  MAX_LIST_ITEM_LENGTH = 80
  MAX_FIXED_SOCIAL_LINKS = 4

  belongs_to :user
  has_many :payments, as: :payable, dependent: :restrict_with_exception
  has_many :social_links, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :visiting_card
  has_one_attached :logo
  has_one_attached :profile_picture

  accepts_nested_attributes_for :social_links, allow_destroy: true, reject_if: :blank_social_link?

  enum :status, { draft: 0, active: 1, expired: 2, archived: 3 }, default: :draft

  scope :not_archived, -> { where(archived_at: nil).where.not(status: :archived) }
  scope :publicly_visible, -> { not_archived.where(status: :active).where("expires_at IS NULL OR expires_at > ?", Time.current) }

  before_validation :sync_individual_business_name
  before_validation :sanitize_repeatable_lists
  before_validation :assign_default_feature_flags
  before_validation :generate_unique_slug, if: -> { slug.blank? && business_name.present? }

  normalizes :business_name, with: ->(v) { v.to_s.strip }
  normalizes :tagline, with: ->(v) { v.to_s.strip.presence }
  normalizes :slug, with: ->(v) { v.to_s.strip.downcase }
  normalizes :phone, with: ->(v) { v.to_s.strip.presence }
  normalizes :secondary_phone, with: ->(v) { v.to_s.strip.presence }
  normalizes :whatsapp, with: ->(v) { v.to_s.gsub(/\D/, "").presence }
  normalizes :email, with: ->(v) { v.to_s.strip.downcase.presence }
  normalizes :secondary_email, with: ->(v) { v.to_s.strip.downcase.presence }
  normalizes :maps_url, with: ->(v) { v.to_s.strip.presence }
  normalizes :business_website, with: ->(v) { v.to_s.strip.presence }
  normalizes :designation, with: ->(v) { v.to_s.strip.presence }
  normalizes :professional_title, with: ->(v) { v.to_s.strip.presence }
  normalizes :bio, with: ->(v) { v.to_s.strip.presence }
  normalizes :about_me, with: ->(v) { v.to_s.strip.presence }
  normalizes :languages, with: ->(v) { v.to_s.strip.presence }
  normalizes :business_description, with: ->(v) { v.to_s.strip.presence }
  normalizes :business_category, with: ->(v) { v.to_s.strip.presence }
  normalizes :business_hours, with: ->(v) { v.to_s.strip.presence }
  normalizes :registration_number, with: ->(v) { v.to_s.strip.presence }
  normalizes :gst_number, with: ->(v) { v.to_s.strip.upcase.presence }
  normalizes :primary_color, with: ->(v) { v.to_s.strip.upcase }
  normalizes :accent_color, with: ->(v) { v.to_s.strip.upcase }

  validates :business_name, presence: true, length: { maximum: 120 }
  validates :tagline, length: { maximum: 160 }, allow_blank: true
  validates :slug, presence: true,
                   uniqueness: { case_sensitive: false },
                   format: { with: SLUG_REGEX, message: "may only contain lowercase letters, numbers, and hyphens" },
                   length: { maximum: 80 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :secondary_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :phone, length: { maximum: 24 }, allow_blank: true
  validates :secondary_phone, length: { maximum: 24 }, allow_blank: true
  validates :whatsapp, format: { with: /\A\d{8,15}\z/, message: "must contain 8 to 15 digits" }, allow_blank: true
  validates :address, length: { maximum: 300 }, allow_blank: true
  validates :designation, length: { maximum: 100 }, allow_blank: true
  validates :professional_title, length: { maximum: 120 }, allow_blank: true
  validates :bio, length: { maximum: 500 }, allow_blank: true
  validates :about_me, length: { maximum: 2000 }, allow_blank: true
  validates :languages, length: { maximum: 200 }, allow_blank: true
  validates :business_description, length: { maximum: 1500 }, allow_blank: true
  validates :business_category, length: { maximum: 100 }, allow_blank: true
  validates :business_hours, length: { maximum: 200 }, allow_blank: true
  validates :registration_number, length: { maximum: 80 }, allow_blank: true
  validates :gst_number, length: { maximum: 30 }, allow_blank: true
  validates :established_year, numericality: { only_integer: true, greater_than_or_equal_to: 1800, less_than_or_equal_to: ->(_) { Time.current.year + 1 } }, allow_nil: true
  validates :primary_color, format: { with: HEX_COLOR_REGEX, message: "must be a valid 6-digit hex color" }
  validates :accent_color, format: { with: HEX_COLOR_REGEX, message: "must be a valid 6-digit hex color" }
  validates :theme_preset, inclusion: { in: THEME_PRESETS.keys }
  validate :validate_maps_url_scheme
  validate :validate_business_website_scheme
  validate :validate_logo_attachment
  validate :validate_profile_picture_attachment

  def self.extract_initials(text, fallback: "DS", max_length: 4)
    words = text.to_s.strip.split(/[\s\-_]+/)
    letters = words.filter_map { |w| w.match(/[[:alnum:]]/)&.[](0) }.join.upcase
    letters.first(max_length).presence || fallback
  end

  def business_initials
    self.class.extract_initials(business_name, fallback: "DS")
  end

  def profile_initials
    source = full_name.presence || business_name
    self.class.extract_initials(source, fallback: "DS")
  end

  def initials
    individual? ? profile_initials : business_initials
  end

  def display_name
    individual? ? (full_name.presence || business_name) : business_name
  end

  def card_type
    candidate = @pending_card_type.presence || (feature_flags.is_a?(Hash) ? feature_flags["card_type"] : nil)
    val = candidate.to_s.strip.downcase
    CARD_TYPES.key?(val) ? val : DEFAULT_CARD_TYPE
  end

  def card_type=(value)
    @pending_card_type = value.to_s.strip.downcase
    merge_meta_flag("card_type", @pending_card_type)
  end

  def business_card?
    card_type == "business"
  end

  def individual?
    card_type == "individual"
  end

  def full_name
    return @pending_full_name unless @pending_full_name.nil?

    feature_flags.is_a?(Hash) ? feature_flags["full_name"].to_s.strip.presence : nil
  end

  def full_name=(value)
    @pending_full_name = value.to_s.strip.first(120).presence
    merge_meta_flag("full_name", @pending_full_name)
  end

  def profile_mode
    candidate = @pending_profile_mode.presence || (feature_flags.is_a?(Hash) ? feature_flags["profile_mode"] : nil)
    val = candidate.to_s.strip.downcase
    PROFILE_MODES.key?(val) ? val : DEFAULT_PROFILE_MODE
  end

  def profile_mode=(value)
    @pending_profile_mode = value.to_s.strip.downcase
    merge_meta_flag("profile_mode", @pending_profile_mode)
  end

  def selected_avatar_id
    candidate = @pending_avatar_id.nil? ? (feature_flags.is_a?(Hash) ? feature_flags["selected_avatar_id"] : nil) : @pending_avatar_id
    id = candidate.to_s.strip
    AvatarLibrary.valid?(id) ? id : nil
  end

  def selected_avatar_id=(value)
    @pending_avatar_id = value.to_s.strip.presence
    merge_meta_flag("selected_avatar_id", @pending_avatar_id)
  end

  def selected_avatar
    AvatarLibrary.find(selected_avatar_id) if selected_avatar_id.present?
  end

  def selected_avatar_url
    AvatarLibrary.url_for(selected_avatar_id)
  end

  def resolved_profile_source
    return :hidden unless feature_enabled?("profile_picture")
    return :upload if profile_mode == "upload" && profile_picture.attached?
    return :avatar if profile_mode == "avatar" && selected_avatar_id.present?

    :initials
  end

  def resolved_logo_source
    return :hidden unless feature_enabled?("logo")
    return :upload if logo.attached?

    :initials
  end

  def feature_enabled?(key)
    flags = DEFAULT_FEATURE_FLAGS.merge(feature_flags.is_a?(Hash) ? feature_flags : {})
    ActiveModel::Type::Boolean.new.cast(flags[key.to_s])
  end

  def logo_shape
    candidate = @pending_logo_shape.presence || (feature_flags.is_a?(Hash) ? feature_flags["logo_shape"] : nil)
    val = candidate.to_s.strip.downcase
    LOGO_SHAPES.key?(val) ? val : DEFAULT_LOGO_SHAPE
  end

  def logo_shape=(value)
    @pending_logo_shape = value.to_s.strip.downcase
    flags = feature_flags.is_a?(Hash) ? feature_flags.dup : {}
    flags["logo_shape"] = @pending_logo_shape
    self.feature_flags = flags
  end

  def safe_logo_shape
    LOGO_SHAPES.key?(logo_shape) ? logo_shape : DEFAULT_LOGO_SHAPE
  end

  def safe_primary_color
    HEX_COLOR_REGEX.match?(primary_color.to_s) ? primary_color : "#0F172A"
  end

  def safe_accent_color
    HEX_COLOR_REGEX.match?(accent_color.to_s) ? accent_color : "#2563EB"
  end

  def safe_maps_url
    safe_http_url(maps_url)
  end

  def safe_business_website
    safe_http_url(business_website)
  end

  def services_list
    Array(services).map { |v| v.to_s.strip }.reject(&:blank?)
  end

  def products_list
    Array(products).map { |v| v.to_s.strip }.reject(&:blank?)
  end

  def languages_list
    languages.to_s.split(/[,;|]+/).map(&:strip).reject(&:blank?)
  end

  def active_social_links
    social_links.select { |l| l.is_active && !l.marked_for_destruction? && l.safe_url.present? }
  end

  def fixed_bottom_social_bar_enabled?
    feature_enabled?("social_links") && feature_enabled?("fixed_bottom_social_bar")
  end

  def fixed_bottom_social_links
    active_social_links.first(MAX_FIXED_SOCIAL_LINKS)
  end

  def price_paise
    MONTHLY_PRICE_PAISE
  end

  def live?
    active? && archived_at.nil? && (expires_at.nil? || expires_at.future?)
  end

  def days_remaining
    return 0 if expires_at.nil? || expires_at.past?

    ((expires_at - Time.current) / 1.day).ceil
  end

  def extend_validity!(days: 30)
    base_time = (expires_at.present? && expires_at.future?) ? expires_at : Time.current
    update!(status: :active, expires_at: base_time + days.days)
  end

  def archive!
    update!(status: :archived, archived_at: Time.current)
  end

  def theme_config
    VisitingCardThemes.find(theme_preset)
  end

  def safe_secondary_color
    cfg = theme_config
    HEX_COLOR_REGEX.match?(cfg[:secondary].to_s) ? cfg[:secondary] : "#0D9488"
  end

  def spec_summary
    enabled = FEATURE_LABELS.select { |key, _| feature_enabled?(key) }.values
    "DigitalSlate #01 Visiting Card Spec (#{MONTHLY_PRICE_DISPLAY})\nType: #{CARD_TYPES[card_type]}\nTheme: #{theme_config[:name]} (#{theme_config[:id]})\nLogo Shape: #{LOGO_SHAPES[safe_logo_shape]}\nProfile Mode: #{PROFILE_MODES[profile_mode]}\nFeatures: #{enabled.join(', ')}\nColors: Primary #{safe_primary_color}, Accent #{safe_accent_color}"
  end

  def to_vcard
    escape = ->(val) { val.to_s.gsub(/\r?\n/, " ").gsub(/([,;\\])/, '\\\\\1') }
    title_val = [designation, professional_title, tagline].find(&:present?)
    lines = [
      "BEGIN:VCARD",
      "VERSION:3.0",
      "FN:#{escape.call(display_name)}",
      "ORG:#{escape.call(business_name)}",
      ("TITLE:#{escape.call(title_val)}" if title_val.present?),
      ("ROLE:#{escape.call(designation)}" if designation.present?),
      ("TEL;TYPE=CELL:#{escape.call(phone)}" if phone.present?),
      ("TEL;TYPE=WORK:#{escape.call(secondary_phone)}" if secondary_phone.present?),
      ("EMAIL:#{escape.call(email)}" if email.present?),
      ("EMAIL;TYPE=WORK:#{escape.call(secondary_email)}" if secondary_email.present?),
      ("URL:#{escape.call(safe_business_website)}" if safe_business_website.present?),
      ("ADR:;;#{escape.call(address)}" if address.present?),
      ("NOTE:#{escape.call(bio)}" if bio.present?),
      "END:VCARD"
    ].compact
    lines.join("\r\n") + "\r\n"
  end

  private

  def sync_individual_business_name
    if individual? && business_name.blank? && full_name.present?
      self.business_name = full_name
    end
  end

  def merge_meta_flag(key, value)
    flags = feature_flags.is_a?(Hash) ? feature_flags.dup : {}
    flags[key] = value
    self.feature_flags = flags
  end

  def assign_default_feature_flags
    raw = feature_flags.is_a?(Hash) ? feature_flags : {}
    sanitized = {}
    DEFAULT_FEATURE_FLAGS.each do |key, default_val|
      sanitized[key] = raw.key?(key) ? ActiveModel::Type::Boolean.new.cast(raw[key]) : default_val
    end

    candidate_shape = @pending_logo_shape.presence || raw["logo_shape"].to_s.strip.downcase
    sanitized["logo_shape"] = LOGO_SHAPES.key?(candidate_shape) ? candidate_shape : DEFAULT_LOGO_SHAPE

    candidate_type = @pending_card_type.presence || raw["card_type"].to_s.strip.downcase
    sanitized["card_type"] = CARD_TYPES.key?(candidate_type) ? candidate_type : DEFAULT_CARD_TYPE

    candidate_name = @pending_full_name.nil? ? raw["full_name"] : @pending_full_name
    sanitized["full_name"] = candidate_name.to_s.strip.first(120).presence

    candidate_mode = @pending_profile_mode.presence || raw["profile_mode"].to_s.strip.downcase
    sanitized["profile_mode"] = PROFILE_MODES.key?(candidate_mode) ? candidate_mode : DEFAULT_PROFILE_MODE

    candidate_avatar = @pending_avatar_id.nil? ? raw["selected_avatar_id"] : @pending_avatar_id
    sanitized["selected_avatar_id"] = AvatarLibrary.valid?(candidate_avatar) ? candidate_avatar.to_s.strip : nil

    self.feature_flags = sanitized
  end

  def generate_unique_slug
    base = business_name.to_s.parameterize.presence || "card"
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

  def blank_social_link?(attrs)
    attrs["id"].blank? && attrs["url"].to_s.strip.blank? && attrs["label"].to_s.strip.blank?
  end

  def sanitize_repeatable_lists
    self.services = normalize_string_array(services)
    self.products = normalize_string_array(products)
  end

  def normalize_string_array(val)
    raw_items = val.is_a?(String) ? val.split(/\r?\n|,/) : Array(val)
    raw_items.map { |item| item.to_s.strip.first(MAX_LIST_ITEM_LENGTH) }
             .reject(&:blank?)
             .uniq { |s| s.downcase }
             .first(MAX_LIST_ITEMS)
  end

  def validate_maps_url_scheme
    return if maps_url.blank?

    uri = URI.parse(maps_url)
    unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?
      errors.add(:maps_url, "must start with http:// or https://")
    end
  rescue URI::InvalidURIError
    errors.add(:maps_url, "is not a valid URL")
  end

  def validate_business_website_scheme
    return if business_website.blank?

    uri = URI.parse(business_website)
    unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?
      errors.add(:business_website, "must start with http:// or https://")
    end
  rescue URI::InvalidURIError
    errors.add(:business_website, "is not a valid URL")
  end

  def validate_logo_attachment
    return unless logo.attached?

    unless ALLOWED_LOGO_TYPES.include?(logo.content_type)
      errors.add(:logo, "must be a PNG, JPG, or WebP image (SVG is not allowed)")
    end

    if logo.byte_size > MAX_LOGO_SIZE
      errors.add(:logo, "must be 2 MB or smaller")
    end
  end

  def validate_profile_picture_attachment
    return unless profile_picture.attached?

    unless ALLOWED_LOGO_TYPES.include?(profile_picture.content_type)
      errors.add(:profile_picture, "must be a PNG, JPG, or WebP image (SVG is not allowed)")
    end

    if profile_picture.byte_size > MAX_LOGO_SIZE
      errors.add(:profile_picture, "must be 2 MB or smaller")
    end
  end
end
