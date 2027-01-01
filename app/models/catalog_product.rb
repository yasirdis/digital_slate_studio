class CatalogProduct < ApplicationRecord
  SLUG_REGEX = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/
  ALLOWED_IMAGE_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_IMAGE_SIZE = 2.megabytes
  MAX_IMAGES = 8
  MAX_SPECS = 40
  MAX_FEATURES = 30

  AVAILABILITY_OPTIONS = {
    "in_stock" => "In Stock",
    "out_of_stock" => "Out of Stock",
    "made_to_order" => "Made to Order",
    "preorder" => "Pre-Order",
    "limited" => "Limited Stock"
  }.freeze

  DEFAULT_FIELD_VISIBILITY = {
    "price" => true,
    "discount" => true,
    "short_description" => true,
    "detailed_description" => true,
    "category" => true,
    "sku" => true,
    "brand" => true,
    "availability" => true,
    "specifications" => true,
    "features" => true,
    "additional_info" => true,
    "enquiry" => true
  }.freeze

  FIELD_VISIBILITY_LABELS = {
    "price" => "Price",
    "discount" => "Discounted Price & Savings",
    "short_description" => "Short Description",
    "detailed_description" => "Detailed Description",
    "category" => "Category Badge",
    "sku" => "Product Code / SKU",
    "brand" => "Brand",
    "availability" => "Availability Status",
    "specifications" => "Specifications Table",
    "features" => "Features & Benefits",
    "additional_info" => "Additional Information",
    "enquiry" => "Contact / WhatsApp Enquiry Button"
  }.freeze

  belongs_to :catalog, inverse_of: :catalog_products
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
  normalizes :sku, with: ->(v) { v.to_s.strip.presence }
  normalizes :brand, with: ->(v) { v.to_s.strip.presence }

  validates :name, presence: true, length: { maximum: 140 }
  validates :slug, presence: true,
                   uniqueness: { scope: :catalog_id, case_sensitive: false },
                   format: { with: SLUG_REGEX, message: "may only contain lowercase letters, numbers, and hyphens" },
                   length: { maximum: 80 }
  validates :short_description, length: { maximum: 400 }, allow_blank: true
  validates :detailed_description, length: { maximum: 5000 }, allow_blank: true
  validates :additional_info, length: { maximum: 2000 }, allow_blank: true
  validates :category, length: { maximum: 80 }, allow_blank: true
  validates :sku, length: { maximum: 60 }, allow_blank: true
  validates :brand, length: { maximum: 80 }, allow_blank: true
  validates :availability, inclusion: { in: AVAILABILITY_OPTIONS.keys }
  validates :price_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :discounted_price_paise, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validate :validate_discount_price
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

  def discounted_price_rupees
    discounted_price_paise.present? ? (discounted_price_paise / 100.0) : nil
  end

  def discounted_price_rupees=(val)
    str = val.to_s.strip
    self.discounted_price_paise = str.blank? ? nil : (BigDecimal(str) * 100).round
  rescue ArgumentError
    self.discounted_price_paise = nil
  end

  def formatted_price
    format_inr(price_paise)
  end

  def formatted_discounted_price
    format_inr(discounted_price_paise)
  end

  def has_discount?
    price_paise.present? && discounted_price_paise.present? && discounted_price_paise < price_paise
  end

  def discount_percent
    return 0 unless has_discount? && price_paise.positive?

    (((price_paise - discounted_price_paise).to_f / price_paise) * 100).round
  end

  def availability_label
    AVAILABILITY_OPTIONS[availability] || "In Stock"
  end

  def show_field?(key)
    flags = DEFAULT_FIELD_VISIBILITY.merge(field_visibility.is_a?(Hash) ? field_visibility : {})
    ActiveModel::Type::Boolean.new.cast(flags[key.to_s])
  end

  def specs_list
    Array(specifications).select { |s| s.is_a?(Hash) && s["key"].present? && s["value"].present? }
  end

  def features_list
    Array(features).map { |f| f.to_s.strip }.reject(&:blank?)
  end

  def specifications_text
    specs_list.map { |s| "#{s['key']}: #{s['value']}" }.join("\n")
  end

  def specifications_text=(raw)
    self.specifications = normalize_specs(raw.to_s)
  end

  def features_text
    features_list.join("\n")
  end

  def features_text=(raw)
    self.features = normalize_features(raw.to_s)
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

    parts = ["Hello #{catalog.business_name}, I'm interested in: #{name}"]
    parts << "(SKU: #{sku})" if sku.present?
    parts << "- #{catalog_url}" if catalog_url.present?
    "https://wa.me/#{wa}?text=#{ERB::Util.url_encode(parts.join(' '))}"
  end

  def seo_title
    "#{name} — #{catalog.business_name}"
  end

  def seo_description
    (short_description.presence || detailed_description.presence || "#{name} from #{catalog.business_name}").to_s.squish.first(158)
  end

  private

  def format_inr(paise)
    return nil if paise.nil?

    rupees = paise / 100.0
    if (rupees % 1).zero?
      "₹#{ActiveSupport::NumberHelper.number_to_delimited(rupees.to_i)}"
    else
      "₹#{ActiveSupport::NumberHelper.number_to_delimited(format('%.2f', rupees))}"
    end
  end

  def normalize_structured_fields
    raw_vis = field_visibility.is_a?(Hash) ? field_visibility : {}
    sanitized_vis = {}
    DEFAULT_FIELD_VISIBILITY.each do |k, default_val|
      sanitized_vis[k] = raw_vis.key?(k) ? ActiveModel::Type::Boolean.new.cast(raw_vis[k]) : default_val
    end
    self.field_visibility = sanitized_vis

    self.specifications = normalize_specs(specifications)
    self.features = normalize_features(features)
  end

  def normalize_specs(raw)
    if raw.is_a?(String)
      raw.split(/\r?\n/).filter_map do |line|
        key, val = line.split(":", 2)
        next if key.blank? || val.blank?

        { "key" => key.strip.first(80), "value" => val.strip.first(200) }
      end.first(MAX_SPECS)
    elsif raw.is_a?(Hash)
      raw.values.filter_map do |entry|
        next unless entry.is_a?(Hash)

        k = entry["key"].to_s.strip.first(80)
        v = entry["value"].to_s.strip.first(200)
        { "key" => k, "value" => v } if k.present? && v.present?
      end.first(MAX_SPECS)
    else
      Array(raw).filter_map do |entry|
        next unless entry.is_a?(Hash)

        k = (entry["key"] || entry[:key]).to_s.strip.first(80)
        v = (entry["value"] || entry[:value]).to_s.strip.first(200)
        { "key" => k, "value" => v } if k.present? && v.present?
      end.first(MAX_SPECS)
    end
  end

  def normalize_features(raw)
    items = raw.is_a?(String) ? raw.split(/\r?\n/) : Array(raw)
    items.map { |f| f.to_s.strip.first(160) }.reject(&:blank?).uniq { |s| s.downcase }.first(MAX_FEATURES)
  end

  def generate_unique_slug
    base = name.to_s.parameterize.presence || "product"
    candidate = base.first(70)
    counter = 2
    while catalog.catalog_products.where(slug: candidate).where.not(id: id).exists?
      candidate = "#{base.first(62)}-#{counter}"
      counter += 1
    end
    self.slug = candidate
  end

  def enforce_catalog_plan_limit
    return unless catalog
    return if catalog.can_add_product?

    errors.add(:base, "Product limit reached for the #{catalog.plan_config[:name]} plan (#{catalog.product_limit}). Upgrade your plan to add more products.")
  end

  def validate_discount_price
    return if discounted_price_paise.nil? || price_paise.nil?
    return if discounted_price_paise <= price_paise

    errors.add(:discounted_price_paise, "cannot be higher than the regular price")
  end

  def validate_images_attachments
    return unless images.attached?

    if images.attachments.size > MAX_IMAGES
      errors.add(:images, "can include at most #{MAX_IMAGES} images per product")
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
