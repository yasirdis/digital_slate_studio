# frozen_string_literal: true

class SocialLink < ApplicationRecord
  ALLOWED_ICON_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_ICON_SIZE = 2.megabytes

  belongs_to :visiting_card
  has_one_attached :custom_icon

  enum :link_kind, { predefined: 0, custom: 1 }, default: :predefined

  scope :ordered, -> { order(:position, :id) }
  scope :active_ordered, -> { where(is_active: true).order(:position, :id) }

  before_validation :normalize_fields

  normalizes :label, with: ->(v) { v.to_s.strip.presence }
  normalizes :url, with: ->(v) { v.to_s.strip }
  normalizes :icon_key, with: ->(v) { v.to_s.strip.downcase.presence }

  validates :url, presence: true, length: { maximum: 500 }
  validates :platform, presence: true, length: { maximum: 40 }
  validates :platform, inclusion: { in: SocialPlatforms.all.keys }, if: :predefined?
  validates :label, presence: { message: "is required for custom links" }, length: { maximum: 60 }, if: :custom?
  validates :label, length: { maximum: 60 }, allow_blank: true, if: :predefined?
  validates :icon_key, inclusion: { in: SocialPlatforms.custom_icons.keys }, allow_blank: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :url, uniqueness: { scope: %i[visiting_card_id platform], case_sensitive: false, message: "has already been added for this platform" }
  validate :validate_url_scheme
  validate :validate_custom_icon_attachment

  def safe_url
    return nil if url.blank?

    uri = URI.parse(url)
    return url if (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?

    nil
  rescue URI::InvalidURIError
    nil
  end

  def display_label
    return label if label.present?

    SocialPlatforms.find(platform)&.dig(:label) || platform.to_s.humanize
  end

  def icon_spec
    SocialPlatforms.icon_for(platform: platform, icon_key: icon_key)
  end

  def brand_color
    icon_spec[:color] || "#2563EB"
  end

  private

  def normalize_fields
    if custom?
      self.platform = "custom"
      self.icon_key = "link" if icon_key.blank?
    else
      self.platform = platform.to_s.strip.downcase
    end
  end

  def validate_url_scheme
    return if url.blank?

    uri = URI.parse(url)
    unless (uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)) && uri.host.present?
      errors.add(:url, "must start with http:// or https://")
    end
  rescue URI::InvalidURIError
    errors.add(:url, "is not a valid URL")
  end

  def validate_custom_icon_attachment
    return unless custom_icon.attached?

    unless ALLOWED_ICON_TYPES.include?(custom_icon.content_type)
      errors.add(:custom_icon, "must be a PNG, JPG, or WebP image (SVG is not allowed)")
    end

    if custom_icon.byte_size > MAX_ICON_SIZE
      errors.add(:custom_icon, "must be 2 MB or smaller")
    end
  end
end
