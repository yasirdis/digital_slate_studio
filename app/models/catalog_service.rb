class CatalogService < ApplicationRecord
  SLUG_REGEX = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
  ALLOWED_IMAGE_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_IMAGE_SIZE = 2.megabytes
  MAX_IMAGES = 8
  MAX_FEATURES = 30

  DEFAULT_FIELD_VISIBILITY = {
    "price" => true,
    "duration" => true,
    "short_description" => true,
    "detailed_description" => true,
    "category" => true,
    "features" => true,
    "additional_info" => true,
    "enquiry" => true
  }.freeze

  FIELD_VISIBILITY_LABELS = {
    "price" => "Pricing",
    "duration" => "Service Duration",
    "short_description" => "Short Description",
    "detailed_description" => "Detailed Description",
    "category" => "Category Badge",
    "features" => "Features & Benefits",
    "additional_info" => "Additional Information",
    "enquiry" => "Contact / WhatsApp Enquiry Button"
  }.freeze

  belongs_to :catalog, inverse_of: :catalog_services
  has_many_attached :images

  enum :status, { active: 0, hidden: 1, archived: 2 }, default: :active

  scope :not_archived, -> { where(archived_at: nil).where.not(status: :archived) }
  scope :publicly_visible, -> { not_archived.where(status: :active).order(:position, :id) }
  scope :featured_first, -> { order(featured: :desc, position: :asc, id: :asc) }

  before_validation :normalize_structured_fields
  before_validation :generate_unique_slug, if: -> { slug.blank? && name.present? && catalog.present? }
  validate :enforce_catalog_plan_limit, on: :create

  normalizes :name, with: ->(v) { v.to_s.strip }
  normalizes :slug, with: ->(v) { v.to_s.strip.downcase }
  normalizes :category, with: ->(v) { v.to_s.strip.presence }
  normalizes :duration, with: ->(v) { v.to_s.strip.presence }
  normalizes :price_label, with: ->(v) { v.to_s.strip.presence }

  validates :name, presence: true, length: { maximum: 140 }
  validates :slug, presence: true,
                   uniqueness: { scope: :catalog_id, case_sensitive: false },
                   format: { with: SLUG_REGEX, message: "may only contain lowercase letters, numbers, and hyphens" },
                   length: { maximum: 80 }
  validates :short_description, length: { maximum: 400 }, allow_blank: true
  validates :detailed_description, length: { maximum: 5000 }, allow_blank: true
  validates :additional_info, length: { maximum: 2000 }, allow_blank: true
  validates :category, length: { maximum: 80 }, allow_blank: true
  validates :duration, length: { maximum: 80 }, allow_blank: true
  validates :price_label, length: { maximum: 80 }, allow_blank: true
  validates :price_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validate :validate_images_attachments

  def price_rupees
    price_paise.present? ? (price_paise / 100.0) : nil
  end

  def price_rupees=(val)
    str = val.to_s.strip
    self.price_paise = str.blank? ? nil : (BigDecimal(str) * 100).round
  rescue ArgumentError
    self.price_paise = nil
  end

  def formatted_price
    return price_label if price_label.present?
    return nil if price_paise.nil?

    rupees = price_paise / 100.0
    if (rupees % 1).zero?
      "₹#{ActiveSupport::NumberHelper.number_to_delimited(rupees.to_i)}"
    else
      "₹#{ActiveSupport::NumberHelper.number_to_delimited(format('%.2f', rupees))}"
    end
  end

  def show_field?(key)
    flags = DEFAULT_FIELD_VISIBILITY.merge(field_visibility.is_a?(Hash) ? field_visibility : {})
    ActiveModel::Type::Boolean.new.cast(flags[key.to_s])
  end

  def features_list
    Array(features).map { |f| f.to_s.strip }.reject(&:blank?)
  end

  def features_text
    features_list.join("\n")
  end

  def features_text=(raw)
    items = raw.to_s.split(/\r?\n/)
    self.features = items.map { |f| f.to_s.strip.first(160) }.reject(&:blank?).uniq { |s| s.downcase }.first(MAX_FEATURES)
  end

  def primary_image
    images.attached? ? images.first : nil
  end

  def archive!
    update!(status: :archived, archived_at: Time.current)
  end

  def whatsapp_enquiry_url(catalog_url: nil)
    wa = catalog.whatsapp.to_s.gsub(/\D/, "")
    return nil if wa.blank?

    parts = ["Hello #{catalog.business_name}, I'd like to enquire about your service: #{name}"]
    parts << "- #{catalog_url}" if catalog_url.present?
    "https://wa.me/#{wa}?text=#{ERB::Util.url_encode(parts.join(' '))}"
  end

  def seo_title
    "#{name} — #{catalog.business_name}"
  end

  def seo_description
    (short_description.presence || detailed_description.presence || "#{name} service from #{catalog.business_name}").to_s.squish.first(158)
  end

  private

  def normalize_structured_fields
    raw_vis = field_visibility.is_a?(Hash) ? field_visibility : {}
    sanitized_vis = {}
    DEFAULT_FIELD_VISIBILITY.each do |k, default_val|
      sanitized_vis[k] = raw_vis.key?(k) ? ActiveModel::Type::Boolean.new.cast(raw_vis[k]) : default_val
    end
    self.field_visibility = sanitized_vis

    items = features.is_a?(String) ? features.split(/\r?\n/) : Array(features)
    self.features = items.map { |f| f.to_s.strip.first(160) }.reject(&:blank?).uniq { |s| s.downcase }.first(MAX_FEATURES)
  end

  def generate_unique_slug
    base = name.to_s.parameterize.presence || "service"
    candidate = base.first(70)
    counter = 2
    while catalog.catalog_services.where(slug: candidate).where.not(id: id).exists?
      candidate = "#{base.first(62)}-#{counter}"
      counter += 1
    end
    self.slug = candidate
  end

  def enforce_catalog_plan_limit
    return unless catalog
    return if catalog.can_add_service?

    errors.add(:base, "Service limit reached for the #{catalog.plan_config[:name]} plan (#{catalog.service_limit}). Upgrade your plan to add more services.")
  end

  def validate_images_attachments
    return unless images.attached?

    if images.attachments.size > MAX_IMAGES
      errors.add(:images, "can include at most #{MAX_IMAGES} images per service")
    end
    images.each do |img|
      unless ALLOWED_IMAGE_TYPES.include?(img.content_type)
        errors.add(:images, "must be PNG, JPG, or WebP images only (SVG is not allowed)")
      end
      if img.byte_size > MAX_IMAGE_SIZE
        errors.add(:images, "must each be 2 MB or smaller")
      end
    end
  end
end
