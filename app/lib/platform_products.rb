# frozen_string_literal: true

# Central registry of DigitalSlate platform products / tools.
# Adding a new product later requires only adding an entry here and wiring its
# dedicated route/dashboard — no redesign of the main platform dashboard needed.
module PlatformProducts
  PRODUCTS = [
    {
      key: "visiting_cards",
      code: "#01",
      name: "Digital Visiting Cards",
      tagline: "Shareable motion-graphics contact cards with 105+ themes",
      description: "Build mobile-first visiting cards with Call, WhatsApp, Maps, QR code, .vcf download, 2D/3D avatars, and social links at /c/:slug.",
      price_label: "₹20/mo",
      status: :live,
      route_prefix: "/c/:slug",
      accent: "#2563EB",
      bg_soft: "#EFF6FF",
      icon: "card"
    },
    {
      key: "product_catalogues",
      code: "#02",
      name: "Product Pages & Catalogues",
      tagline: "Showcase your products with instant inquiry links",
      description: "Clean digital catalogues with product photos, pricing, categories, and direct WhatsApp ordering for local shops and sellers.",
      price_label: "₹20/mo",
      status: :coming_soon,
      route_prefix: "/p/:slug",
      accent: "#0D9488",
      bg_soft: "#F0FDFA",
      icon: "catalog"
    },
    {
      key: "restaurant_menus",
      code: "#03",
      name: "Restaurant QR Menus",
      tagline: "Fast mobile menus for cafes, bakeries & restaurants",
      description: "Publish categorized food & drink menus with prices, dietary badges, and instant table QR codes at /m/:slug.",
      price_label: "₹20/mo",
      status: :coming_soon,
      route_prefix: "/m/:slug",
      accent: "#D97706",
      bg_soft: "#FFFBEB",
      icon: "menu"
    },
    {
      key: "business_pages",
      code: "#04",
      name: "Business Pages",
      tagline: "Simple one-page storefronts for small businesses",
      description: "Launch a fast, mobile-ready business profile with services, gallery, hours, testimonials, and contact actions.",
      price_label: "₹20/mo",
      status: :coming_soon,
      route_prefix: "/b/:slug",
      accent: "#4F46E5",
      bg_soft: "#EEF2FF",
      icon: "building"
    },
    {
      key: "event_invites",
      code: "#05",
      name: "Event Invites",
      tagline: "Clean shareable invitations with maps & RSVP",
      description: "Share digital event invites for openings, workshops, and family gatherings with schedule and venue directions at /e/:slug.",
      price_label: "₹10–₹20",
      status: :coming_soon,
      route_prefix: "/e/:slug",
      accent: "#DB2777",
      bg_soft: "#FDF2F8",
      icon: "calendar"
    },
    {
      key: "resumes_invoices",
      code: "#06",
      name: "Resumes & Invoices",
      tagline: "Single-page resumes and simple GST-ready invoices",
      description: "Create clean, printable resumes for students and freelancers, plus honest flat-priced billing invoices.",
      price_label: "₹10–₹20",
      status: :coming_soon,
      route_prefix: nil,
      accent: "#475569",
      bg_soft: "#F1F5F9",
      icon: "document"
    }
  ].freeze

  ICONS = {
    "card" => [
      "M3 7a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7z",
      "M7 11a1.5 1.5 0 1 0 3 0 1.5 1.5 0 0 0-3 0z",
      "M13 10h4",
      "M13 14h3",
      "M6 16c.6-1.4 1.6-2 2.5-2s1.9.6 2.5 2"
    ],
    "catalog" => [
      "M4 6a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6z",
      "M14 6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2V6z",
      "M4 16a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-2z",
      "M14 16a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v2a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2v-2z"
    ],
    "menu" => [
      "M5 4h14a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z",
      "M8 9h8",
      "M8 13h8",
      "M8 17h5"
    ],
    "building" => [
      "M4 20h16",
      "M6 20V5a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v15",
      "M14 9h3a1 1 0 0 1 1 1v10",
      "M9 8h2",
      "M9 12h2",
      "M9 16h2"
    ],
    "calendar" => [
      "M4 7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V7z",
      "M8 3v4",
      "M16 3v4",
      "M4 10h16"
    ],
    "document" => [
      "M6 3h8l4 4v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z",
      "M14 3v4h4",
      "M8 12h8",
      "M8 16h6"
    ]
  }.freeze

  class << self
    def all
      PRODUCTS
    end

    def live
      PRODUCTS.select { |p| p[:status] == :live }
    end

    def coming_soon
      PRODUCTS.select { |p| p[:status] == :coming_soon }
    end

    def find(key)
      PRODUCTS.find { |p| p[:key] == key.to_s }
    end

    def icon_paths(key)
      ICONS[key.to_s] || ICONS["card"]
    end
  end
end
