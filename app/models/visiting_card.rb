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
  MONTHLY_PRICE_PAISE = 2000
  MONTHLY_PRICE_DISPLAY = "₹20/mo"

  THEME_PRESETS = VisitingCardThemes::BY_ID.transform_values do |theme|
    { label: theme[:name], primary: theme[:primary], accent: theme[:accent], secondary: theme[:secondary], category: theme[:category] }
  end.freeze

  # Original 3 quick presets kept for backward compatibility in tests/UI references.
  LEGACY_THEME_PRESETS = %w[slate emerald minimal].freeze

  DEFAULT_FEATURE_FLAGS = {
    "logo" => true,
    "colors" => true,
    "call" => true,
    "email" => true,
    "maps" => true,
    "vcf" => true,
    "qr" => true,
    "footer" => true
  }.freeze

  FEATURE_LABELS = {
    "logo" => "Custom Logo Upload",
    "colors" => "Custom Brand Colors",
    "call" => "Call & WhatsApp",
    "email" => "Email Button",
    "maps" => "Google Maps Link",
    "vcf" => "Save Contact (.vcf)",
    "qr" => "Shareable QR Code",
    "footer" => "Viral Footer Badge"
  }.freeze

  belongs_to :user
  has_many :payments, as: :payable, dependent: :restrict_with_exception
  has_one_attached :logo

  enum :status, { draft: 0, active: 1, expired: 2, archived: 3 }, default: :draft

  scope :not_archived, -> { where(archived_at: nil).where.not(status: :archived) }
  scope :publicly_visible, -> { not_archived.where(status: :active).where("expires_at IS NULL OR expires_at > ?", Time.current) }

  before_validation :assign_default_feature_flags
  before_validation :generate_unique_slug, if: -> { slug.blank? && business_name.present? }

  normalizes :business_name, with: ->(v) { v.to_s.strip }
  normalizes :tagline, with: ->(v) { v.to_s.strip.presence }
  normalizes :slug, with: ->(v) { v.to_s.strip.downcase }
  normalizes :phone, with: ->(v) { v.to_s.strip.presence }
  normalizes :whatsapp, with: ->(v) { v.to_s.gsub(/\D/, "").presence }
  normalizes :email, with: ->(v) { v.to_s.strip.downcase.presence }
  normalizes :maps_url, with: ->(v) { v.to_s.strip.presence }
  normalizes :primary_color, with: ->(v) { v.to_s.strip.upcase }
  normalizes :accent_color, with: ->(v) { v.to_s.strip.upcase }

  validates :business_name, presence: true, length: { maximum: 120 }
  validates :tagline, length: { maximum: 160 }, allow_blank: true
  validates :slug, presence: true,
                   uniqueness: { case_sensitive: false },
                   format: { with: SLUG_REGEX, message: "may only contain lowercase letters, numbers, and hyphens" },
                   length: { maximum: 80 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :phone, length: { maximum: 24 }, allow_blank: true
  validates :whatsapp, format: { with: /\A\d{8,15}\z/, message: "must contain 8 to 15 digits" }, allow_blank: true
  validates :address, length: { maximum: 300 }, allow_blank: true
  validates :primary_color, format: { with: HEX_COLOR_REGEX, message: "must be a valid 6-digit hex color" }
  validates :accent_color, format: { with: HEX_COLOR_REGEX, message: "must be a valid 6-digit hex color" }
  validates :theme_preset, inclusion: { in: THEME_PRESETS.keys }
  validate :validate_maps_url_scheme
  validate :validate_logo_attachment

  def initials
    words = business_name.to_s.strip.split(/\s+/).first(2)
    letters = words.map { |w| w[0] }.join.upcase
    letters.presence || "DS"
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
    return nil if maps_url.blank?

    uri = URI.parse(maps_url)
    return maps_url if uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

    nil
  rescue URI::InvalidURIError
    nil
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
    "DigitalSlate #01 Visiting Card Spec (#{MONTHLY_PRICE_DISPLAY})\nTheme: #{theme_config[:name]} (#{theme_config[:id]})\nLogo Shape: #{LOGO_SHAPES[safe_logo_shape]}\nFeatures: #{enabled.join(', ')}\nColors: Primary #{safe_primary_color}, Accent #{safe_accent_color}"
  end

  def to_vcard
    escape = ->(val) { val.to_s.gsub(/\r?\n/, " ").gsub(/([,;\\])/, '\\\\\1') }
    lines = [
      "BEGIN:VCARD",
      "VERSION:3.0",
      "FN:#{escape.call(business_name)}",
      "ORG:#{escape.call(business_name)}",
      "TITLE:#{escape.call(tagline)}",
      ("TEL;TYPE=CELL:#{escape.call(phone)}" if phone.present?),
      ("EMAIL:#{escape.call(email)}" if email.present?),
      ("ADR:;;#{escape.call(address)}" if address.present?),
      "END:VCARD"
    ].compact
    lines.join("\r\n") + "\r\n"
  end

  private

  def assign_default_feature_flags
    raw = feature_flags.is_a?(Hash) ? feature_flags : {}
    sanitized = {}
    DEFAULT_FEATURE_FLAGS.each do |key, default_val|
      sanitized[key] = raw.key?(key) ? ActiveModel::Type::Boolean.new.cast(raw[key]) : default_val
    end
    candidate_shape = @pending_logo_shape.presence || raw["logo_shape"].to_s.strip.downcase
    sanitized["logo_shape"] = LOGO_SHAPES.key?(candidate_shape) ? candidate_shape : DEFAULT_LOGO_SHAPE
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

  def validate_maps_url_scheme
    return if maps_url.blank?

    uri = URI.parse(maps_url)
    unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?
      errors.add(:maps_url, "must start with http:// or https://")
    end
  rescue URI::InvalidURIError
    errors.add(:maps_url, "is not a valid URL")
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
end
