# frozen_string_literal: true

# Configurable pricing plans for DigitalSlate Product & Service Catalogs.
#
# Billing Rule:
#   - Billing is intentionally configurable (no recurring billing / no auto-renewals assumed).
#   - All amounts are computed strictly server-side in paise (INR).
#
# Service Limit Business Rule (explicit, configurable):
#   - COUNTING_MODE = :separate_matching_allowance
#     Each plan grants a product limit AND a separate matching service limit equal to the
#     product limit (e.g. Starter allows up to 3 products AND up to 3 services).
#   - Set COUNTING_MODE = :products_only if services should be unlimited, or :combined to
#     share one combined quota between products and services.
module CatalogPlans
  DEFAULT_PLAN_KEY = "basic"
  COUNTING_MODE = :separate_matching_allowance
  DEFAULT_PERIOD_DAYS = nil # nil => no expiry / non-recurring until billing cycle is configured
  AUTO_RENEW = false

  PLANS = {
    "basic" => {
      key: "basic",
      name: "Basic",
      product_limit: 1,
      service_limit: 1,
      price_paise: 3900,
      badge: "Starter Single Item",
      description: "Ideal for showcasing 1 hero product or 1 signature service with full website customization."
    },
    "starter" => {
      key: "starter",
      name: "Starter",
      product_limit: 3,
      service_limit: 3,
      price_paise: 8900,
      badge: "Small Showcase",
      description: "Perfect for boutiques, home sellers, and solo consultants with a compact lineup."
    },
    "growth" => {
      key: "growth",
      name: "Growth",
      product_limit: 8,
      service_limit: 8,
      price_paise: 19900,
      badge: "Most Popular",
      description: "Built for growing shops, studios, and local brands adding galleries and detail pages."
    },
    "business" => {
      key: "business",
      name: "Business",
      product_limit: 50,
      service_limit: 50,
      price_paise: 49900,
      badge: "Full Catalog",
      description: "Comprehensive digital storefront for retail stores, clinics, restaurants, and manufacturers."
    },
    "enterprise" => {
      key: "enterprise",
      name: "Enterprise",
      product_limit: 200,
      service_limit: 200,
      price_paise: 149900,
      badge: "Large Inventory",
      description: "High-capacity catalog for distributors, factories, and multi-line businesses."
    }
  }.freeze

  ORDER = PLANS.keys.freeze

  class << self
    def all
      ORDER.map { |k| PLANS[k] }
    end

    def valid?(key)
      PLANS.key?(key.to_s)
    end

    def find(key)
      PLANS[key.to_s] || PLANS[DEFAULT_PLAN_KEY]
    end

    def price_paise_for(key)
      find(key)[:price_paise]
    end

    def formatted_price(key_or_paise)
      paise = key_or_paise.is_a?(Integer) ? key_or_paise : price_paise_for(key_or_paise)
      rupees = paise / 100
      "₹#{ActiveSupport::NumberHelper.number_to_delimited(rupees)}"
    end

    def service_rule_summary(plan)
      case COUNTING_MODE
      when :products_only
        "Unlimited services included"
      when :combined
        "#{plan[:product_limit]} total items (products + services combined)"
      else
        "Up to #{plan[:service_limit]} #{plan[:service_limit] == 1 ? 'service' : 'services'} (separate matching allowance)"
      end
    end

    def counting_mode_label
      case COUNTING_MODE
      when :products_only
        "Products count toward the plan limit; services are unlimited."
      when :combined
        "Products and services share the plan's combined item limit."
      else
        "Each plan grants separate matching allowances for products and services (e.g., 3 products + 3 services)."
      end
    end

    def rank(key)
      ORDER.index(key.to_s) || 0
    end

    def upgrade_options(current_plan_key)
      current_rank = rank(current_plan_key)
      all.select { |p| rank(p[:key]) > current_rank }
    end

    def next_plan(current_plan_key)
      upgrade_options(current_plan_key).first
    end

    def billing_period_days
      configured = ENV["CATALOG_BILLING_PERIOD_DAYS"].to_i
      return configured if configured.between?(1, 365)

      DEFAULT_PERIOD_DAYS
    end

    def billing_note
      days = billing_period_days
      if days
        "One-time manual payment for #{days} days • Zero auto-renewal"
      else
        "Flexible one-time plan • No recurring billing or auto-renewal"
      end
    end

    def product_limit_for(key)
      find(key)[:product_limit]
    end

    def service_limit_for(key)
      return Float::INFINITY if COUNTING_MODE == :products_only

      find(key)[:service_limit]
    end

    def can_add_product?(plan_key:, current_products_count:, current_services_count: 0)
      limit = product_limit_for(plan_key)
      used = (COUNTING_MODE == :combined) ? (current_products_count + current_services_count) : current_products_count
      used < limit
    end

    def can_add_service?(plan_key:, current_services_count:, current_products_count: 0)
      return true if COUNTING_MODE == :products_only

      limit = service_limit_for(plan_key)
      used = (COUNTING_MODE == :combined) ? (current_products_count + current_services_count) : current_services_count
      used < limit
    end
  end
end
