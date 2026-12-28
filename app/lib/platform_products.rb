# frozen_string_literal: true

# Central single-source-of-truth registry of DigitalSlate platform products.
# Reused by BOTH the Public Landing Page and the Logged-In Platform Dashboard.
module PlatformProducts
  PRODUCTS = [
    {
      key: "visiting_cards",
      code: "#01",
      name: "Digital Visiting Cards",
      tagline: "Share business & contact details instantly with a link and QR code",
      description: "Mobile-first digital visiting cards with 105+ themes (including 3D & animated styles), Call, WhatsApp, Email, Maps, QR code, .vcf contact download, 2D/3D avatars, and social links.",
      price_label: "₹20/mo",
      status: :live,
      availability_label: "Available Now",
      route_prefix: "/c/:slug",
      accent: "#2563EB",
      bg_soft: "#EFF6FF",
      icon: "card",
      who_for: "Shopkeepers, freelancers, doctors, lawyers, consultants, realtors & professionals",
      problem: "Paper cards get lost, run out, and force costly reprints every time a phone number or service changes.",
      benefits: [
        "Share instantly via QR code, WhatsApp, or direct link",
        "One-tap Call, WhatsApp, Email, Directions & .vcf save",
        "Update details, themes, logos & links anytime with zero reprints"
      ],
      use_cases: [
        "Client meetings, networking events & trade shows",
        "Countertop QR stands for local shops & clinics",
        "Email signatures & social bio links"
      ],
      how_to_start: "Pick a theme from 105+ designs, customize and preview free, then activate for ₹20/mo."
    },
    {
      key: "product_catalogues",
      code: "#02",
      name: "Digital Product Pages",
      tagline: "Showcase products, photos, prices & details in one shareable link",
      description: "Organized digital product catalogues with images, descriptions, pricing, categories, and direct customer inquiry links.",
      price_label: "₹20/mo",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/p/:slug",
      accent: "#0D9488",
      bg_soft: "#F0FDFA",
      icon: "catalog",
      who_for: "Retail stores, boutiques, bakeries, wholesalers, artisans & home sellers",
      problem: "Sending dozens of separate photos and prices over chat confuses buyers and slows down sales.",
      benefits: [
        "One clean link containing every product, price & photo",
        "Faster browsing on mobile with category filtering",
        "Direct WhatsApp or phone inquiry per product"
      ],
      use_cases: [
        "Sharing seasonal stock lists with repeat customers",
        "Displaying wholesale ranges without building a full store",
        "In-shop QR catalogues for out-of-display items"
      ],
      how_to_start: "Launching soon — request early access or custom catalogue development via the enquiry form."
    },
    {
      key: "restaurant_menus",
      code: "#03",
      name: "Restaurant Digital Menus",
      tagline: "Let customers browse updated menus instantly via table QR codes",
      description: "Fast, appetizing mobile menus for restaurants, cafes, bakeries, and cloud kitchens hosted at /m/:slug.",
      price_label: "₹20/mo",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/m/:slug",
      accent: "#D97706",
      bg_soft: "#FFFBEB",
      icon: "menu",
      who_for: "Cafes, restaurants, bakeries, juice bars, caterers & food trucks",
      problem: "Printed menus tear, stain, and become outdated every time prices or daily specials change.",
      benefits: [
        "Instant price & item updates without reprinting",
        "Clean mobile layout organized by category",
        "Eco-friendly table QR scanning for guests"
      ],
      use_cases: [
        "Dine-in table QR stands and takeaway counters",
        "Sharing daily specials over WhatsApp",
        "Catering packages & event menu links"
      ],
      how_to_start: "Launching soon — tell us your menu structure if you'd like a custom menu built earlier."
    },
    {
      key: "business_pages",
      code: "#04",
      name: "Business Pages",
      tagline: "A crisp online presence with services, hours, contacts & socials",
      description: "Clean single-page business profiles with overview, services, gallery, business hours, location map, and verified social links.",
      price_label: "₹20/mo",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/b/:slug",
      accent: "#4F46E5",
      bg_soft: "#EEF2FF",
      icon: "building",
      who_for: "Local service providers, clinics, studios, coaching centers & startups",
      problem: "Full websites are expensive to build and maintain when you only need a trustworthy, mobile-first page.",
      benefits: [
        "Professional web presence ready in minutes",
        "Clear service list, hours, directions & inquiry buttons",
        "Zero complex hosting or maintenance headaches"
      ],
      use_cases: [
        "Google Business Profile website link",
        "Sharing complete business info with new leads",
        "Showcasing registration, GST & operating hours"
      ],
      how_to_start: "Launching soon — start with a Digital Visiting Card today or request a custom Business Page."
    },
    {
      key: "custom_solutions",
      code: "#05",
      name: "Custom Digital Solutions",
      tagline: "Tailored digital products built around your exact workflow",
      description: "Need a unique QR workflow, vehicle parking privacy tag, custom card layout, or tailored business tool? We build to match your scope and budget.",
      price_label: "Custom Scope",
      status: :custom,
      availability_label: "Available by Enquiry",
      route_prefix: nil,
      accent: "#0F172A",
      bg_soft: "#F1F5F9",
      icon: "sparkles",
      who_for: "Growing businesses, housing societies, vehicle owners, agencies & teams",
      problem: "Off-the-shelf apps often miss the specific features, privacy controls, or branding your workflow requires.",
      benefits: [
        "Extend existing DigitalSlate products with custom features",
        "Scope and pricing matched to your budget",
        "Direct feedback loop — suggest ideas and improvements"
      ],
      use_cases: [
        "Vehicle parking contact QR tags with phone privacy",
        "Team-wide branded digital visiting cards",
        "Custom booking, catalogue, or inquiry flows"
      ],
      how_to_start: "Send us your idea through the Request Customization form below and we'll follow up."
    },
    {
      key: "event_invites",
      code: "#06",
      name: "Event Invites & More",
      tagline: "Shareable invites, resumes & simple invoices — coming ahead",
      description: "Modular tools for digital invitations (/e/:slug), single-page resumes, and straightforward flat-priced invoicing.",
      price_label: "₹10–₹20",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/e/:slug",
      accent: "#DB2777",
      bg_soft: "#FDF2F8",
      icon: "calendar",
      who_for: "Families, event planners, students, freelancers & small offices",
      problem: "Simple everyday digital tasks shouldn't require bloated subscriptions or complicated design software.",
      benefits: [
        "Shareable mobile-first links and printable layouts",
        "Transparent flat pricing with zero auto-debit",
        "Built on the same reliable DigitalSlate account"
      ],
      use_cases: [
        "Store openings, workshops & family gatherings",
        "Clean student & freelancer resumes",
        "Simple digital bills for small services"
      ],
      how_to_start: "On our roadmap — share feature requests anytime via the form below."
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
    "sparkles" => [
      "M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3z",
      "M19 3v4",
      "M21 5h-4",
      "M5 17v3",
      "M6.5 18.5h-3"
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
      PRODUCTS.select { |p| p[:status] != :live }
    end

    def find(key)
      PRODUCTS.find { |p| p[:key] == key.to_s }
    end

    def icon_paths(key)
      ICONS[key.to_s] || ICONS["card"]
    end
  end
end
