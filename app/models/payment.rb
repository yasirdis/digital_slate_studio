class Payment < ApplicationRecord
  ALLOWED_METHODS = %w[upi card_netbanking].freeze
  DEFAULT_CURRENCY = "INR"
  DEFAULT_PERIOD_DAYS = 30

  belongs_to :user
  belongs_to :payable, polymorphic: true

  enum :status, { pending: 0, paid: 1, failed: 2, refunded: 3 }, default: :pending

  scope :not_archived, -> { where(archived_at: nil) }
  scope :recent_first, -> { order(created_at: :desc) }

  validates :amount_paise, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :currency, presence: true, inclusion: { in: [ DEFAULT_CURRENCY ] }
  validates :payment_method, presence: true, inclusion: { in: ALLOWED_METHODS }
  validates :period_days, presence: true, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 365 }
  validates :gateway_order_id, uniqueness: true, allow_nil: true
  validates :gateway_payment_id, uniqueness: true, allow_nil: true

  # Always computes amount server-side from the payable model — never trusts client input.
  def self.server_amount_paise_for(payable)
    return payable.price_paise if payable.respond_to?(:price_paise)

    raise ArgumentError, "Unsupported payable type: #{payable.class.name}"
  end

  def amount_rupees
    amount_paise / 100
  end

  def formatted_amount
    "₹#{amount_rupees}"
  end

  def plan_label
    case payable_type
    when "VisitingCard"
      "#01 Visiting Card (Manual)"
    when "Catalog"
      target = metadata.is_a?(Hash) ? metadata["target_plan_key"] : nil
      plan = CatalogPlans.find(target || payable&.plan_key)
      "Digital Catalog — #{plan[:name]} Plan"
    else
      "DigitalSlate Tool"
    end
  end

  # Verifies HMAC-SHA256 webhook signature using constant-time comparison.
  def self.valid_webhook_signature?(payload:, signature:, secret:)
    return false if payload.blank? || signature.blank? || secret.blank?

    expected = OpenSSL::HMAC.hexdigest("SHA256", secret, payload)
    ActiveSupport::SecurityUtils.secure_compare(expected, signature.to_s.strip)
  end

  # Marks payment as paid idempotently and extends the payable tool's validity.
  def mark_paid!(gateway_payment_id: nil)
    transaction do
      lock!
      return false if paid?

      update!(
        status: :paid,
        paid_at: Time.current,
        gateway_payment_id: gateway_payment_id.presence || self.gateway_payment_id
      )
      if payable.is_a?(Catalog) && metadata.is_a?(Hash) && metadata["target_plan_key"].present?
        catalog_days = metadata["flexible_billing"] ? nil : period_days
        payable.apply_paid_plan!(metadata["target_plan_key"], period_days: catalog_days)
      elsif payable.respond_to?(:extend_validity!)
        payable.extend_validity!(days: period_days)
      end
    end
    true
  end
end
