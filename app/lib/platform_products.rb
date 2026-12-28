# frozen_string_literal: true

# Central single-source-of-truth registry of DigitalSlate platform products.
# Reused by the Public Landing Page, Dedicated Product Pages (/products/:slug),
# and the Logged-In Platform Dashboard.
module PlatformProducts
  PRODUCTS = [
    {
      key: "visiting_cards",
      slug: "digital-visiting-cards",
      featured_on_home: true,
      code: "#01",
      name: "Digital Visiting Cards",
      tagline: "Share business & contact details instantly with a link and QR code",
      short_description: "Create and share your professional identity digitally.",
      description: "Mobile-first digital visiting cards with 105+ themes (including 3D & animated styles), Call, WhatsApp, Email, Maps, QR code, .vcf contact download, 2D/3D avatars, and social links.",
      seo_title: "Digital Visiting Cards — DigitalSlate",
      seo_description: "Create mobile-first digital visiting cards with 105+ themes, QR sharing, one-tap Call & WhatsApp, and .vcf downloads. Free live preview, flat ₹20/mo with zero auto-renewals.",
      price_label: "₹20/mo",
      pricing_status: :live,
      pricing_subtitle: "Simple flat monthly plan. Free live preview before you pay.",
      pricing_included: [
        "Dedicated shareable link hosted at /c/:slug",
        "Access to 105+ classic, modern, animated & 3D themes",
        "One-tap Call, WhatsApp, Email & Google Maps buttons",
        "Built-in QR code and downloadable .vcf contact file",
        "Logo upload (PNG/JPG/WebP, up to 2 MB) or 2D/3D avatars",
        "Social links, custom links, services, products & hours",
        "Per-feature visibility toggles without losing saved data",
        "Manual renewal only — zero hidden fees or auto-debit"
      ],
      pricing_customization_note: "Custom card layouts, bulk team rollouts, or specialized workflow integrations are quoted separately based on project scope.",
      status: :live,
      availability_label: "Available Now",
      route_prefix: "/c/:slug",
      accent: "#2563EB",
      accent_secondary: "#0D9488",
      bg_soft: "#EFF6FF",
      icon: "card",
      illustration: "visiting_card_3d",
      hero_intro: "Replace fragile paper cards with a fast, interactive digital identity that works on every phone, shares with one scan, and updates anytime without reprinting.",
      overview: "DigitalSlate Visiting Cards live at a clean, memorable URL (/c/:slug). Customers can tap to call, message on WhatsApp, email, open directions on Google Maps, view your services and hours, browse your social profiles, or save your complete details straight to their phone contacts via a .vcf file.",
      who_for: "Shopkeepers, freelancers, doctors, lawyers, consultants, realtors & professionals",
      problem: "Paper cards get lost, run out, and force costly reprints every time a phone number or service changes.",
      features: [
        { title: "105+ Themes Including 3D", description: "Choose from minimal corporate, modern, creative, industry-specific, and interactive 3D motion styles." },
        { title: "One-Tap Contact Actions", description: "Direct Call, WhatsApp, Email, and Google Maps links make reaching you effortless on mobile." },
        { title: "QR Code & .vcf Download", description: "Share in person with a scannable QR code and let contacts save your number in one tap." },
        { title: "Logo & 2D/3D Avatars", description: "Upload your brand logo (circle, square, or rectangle) or pick from 100 built-in 2D and 3D avatars." },
        { title: "Rich Business Details", description: "Display designation, bio, services, products, business hours, website, registration & GST details." },
        { title: "Privacy & Feature Toggles", description: "Hide or show individual fields anytime from the 4-tab studio without deleting your stored data." }
      ],
      benefits: [
        "Share instantly via QR code, WhatsApp, or direct link",
        "One-tap Call, WhatsApp, Email, Directions & .vcf save",
        "Update details, themes, logos & links anytime with zero reprints"
      ],
      benefits_split: {
        business: [
          "Eliminate recurring printing expenses when details or offerings change.",
          "Make a memorable, modern first impression with animated and clean themes.",
          "Control exactly what is public using per-field visibility toggles.",
          "Pay a transparent flat ₹20/mo with manual renewals and zero auto-debit."
        ],
        customer: [
          "Save verified contact info directly to their phone address book in one tap.",
          "Reach you on WhatsApp, phone, or email without typing numbers manually.",
          "Find your shop directions, hours, and services instantly on any phone.",
          "Zero app downloads required — opens cleanly in any mobile browser."
        ]
      },
      use_cases: [
        { title: "Client Meetings & Networking", description: "Share your live card link or QR code during meetings, conferences, and trade shows." },
        { title: "Countertop QR Stands", description: "Display a printed QR at local shops, clinics, salons, and offices for instant contact saving." },
        { title: "Signatures & Social Bios", description: "Paste your /c/:slug link into email signatures, Instagram bios, and WhatsApp Business profiles." }
      ],
      how_it_works: [
        { step: "1", title: "Choose a Theme", description: "Browse 105+ designs across 3D, modern, creative, industry, and classic categories." },
        { step: "2", title: "Customize Your Details", description: "Add contact details, logo or avatar, social links, services, and toggle features in the 4-tab studio." },
        { step: "3", title: "Preview for Free", description: "Inspect your card in both Mobile View and Desktop View before spending anything." },
        { step: "4", title: "Activate & Share", description: "Go live for flat ₹20/mo (manual renewal) and share your link or QR code anywhere." }
      ],
      customization: "Need a bespoke layout, custom brand motion effect, team-wide employee cards, or an integration tailored to your organization? Request customization below and we'll scope it clearly with you before starting.",
      how_to_start: "Pick a theme from 105+ designs, customize and preview free, then activate for ₹20/mo.",
      faqs: [
        { q: "Can I preview my visiting card before paying?", a: "Yes. Sign up, pick any theme, add your details, logo, avatar, and links, and preview your complete card free on both mobile and desktop layouts before activating." },
        { q: "How much does a Digital Visiting Card cost?", a: "The standard #01 Digital Visiting Card is flat ₹20/month with manual renewals only. There are no hidden fees and no automatic debits." },
        { q: "Can I edit my details or change themes after publishing?", a: "Yes. Update your phone number, services, social links, logo shape, or theme anytime from the editor and changes reflect immediately at your /c/:slug link." },
        { q: "Do visitors need to install an app to view my card?", a: "No. Your card opens instantly in any smartphone or desktop browser and supports direct .vcf contact downloads." },
        { q: "Can I request custom features or cards for my team?", a: "Yes. Use the Request Customization form on this page to discuss custom branding, team setups, or specialized requirements." }
      ]
    },
    {
      key: "product_catalogues",
      slug: "digital-product-pages",
      featured_on_home: true,
      code: "#02",
      name: "Digital Product Pages",
      tagline: "Showcase products, photos, prices & details in one shareable link",
      short_description: "Showcase your products, images and prices through one shareable link.",
      description: "Organized digital product catalogues with images, descriptions, pricing, categories, and direct customer inquiry links.",
      seo_title: "Digital Product Pages — DigitalSlate",
      seo_description: "Showcase your products, photos, prices, and categories in one clean shareable link. Coming soon on DigitalSlate — request early access or a custom build.",
      price_label: "Coming Soon",
      pricing_status: :upcoming,
      pricing_subtitle: "Standard flat pricing will be announced at launch — no pre-orders or hidden commitments.",
      pricing_included: [
        "Transparent flat-rate launch pricing (no commissions)",
        "Dedicated shareable catalogue link at /p/:slug",
        "Free live preview before activating once launched",
        "Manual renewal model aligned with DigitalSlate standards"
      ],
      pricing_customization_note: "Need a digital product catalogue before the self-serve launch? Request a custom build and pricing will be scoped based on your catalogue size and features.",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/p/:slug",
      accent: "#0D9488",
      accent_secondary: "#2563EB",
      bg_soft: "#F0FDFA",
      icon: "catalog",
      illustration: "product_catalogue_3d",
      hero_intro: "Stop sending dozens of scattered photos and price texts over chat. Organize your catalog into one crisp, mobile-friendly product showcase customers love browsing.",
      overview: "Digital Product Pages are designed for sellers who want a clean, fast way to display offerings without setting up a heavy e-commerce store. Organize products into categories, show clear pricing and descriptions, and let interested buyers reach out directly for each item.",
      who_for: "Retail stores, boutiques, bakeries, wholesalers, artisans & home sellers",
      problem: "Sending dozens of separate photos and prices over chat confuses buyers and slows down sales.",
      features: [
        { title: "Category Organization", description: "Group products logically so shoppers find what they need without endless scrolling." },
        { title: "Clean Photo & Price Cards", description: "Present crisp imagery, short specs, availability status, and transparent pricing." },
        { title: "Direct Item Inquiries", description: "Planned one-tap WhatsApp or phone inquiry actions referencing the exact product." },
        { title: "Instant Updates", description: "Planned dashboard controls to adjust prices, descriptions, and featured items anytime." },
        { title: "Mobile-First Speed", description: "Lightweight layout designed to load quickly even on everyday mobile data connections." },
        { title: "Shareable Link & QR", description: "Share one link in chats or print a QR code for in-store counter and display stands." }
      ],
      benefits: [
        "One clean link containing every product, price & photo",
        "Faster browsing on mobile with category filtering",
        "Direct WhatsApp or phone inquiry per product"
      ],
      benefits_split: {
        business: [
          "Save hours replying with repetitive photo sets and price lists in chat apps.",
          "Present products consistently with structured categories and clear descriptions.",
          "Update stock status or pricing in one place instead of resending PDFs."
        ],
        customer: [
          "Browse the full lineup comfortably on mobile with clean images and pricing.",
          "No bloated e-commerce accounts or confusing checkout steps just to ask a question.",
          "Inquire directly about the specific item they want in a single tap."
        ]
      },
      use_cases: [
        { title: "Seasonal Collections & Stock Lists", description: "Share updated festive or seasonal ranges with repeat buyers over WhatsApp." },
        { title: "Wholesale Line Sheets", description: "Display wholesale SKUs, variants, and descriptions without building a full online store." },
        { title: "In-Store Extended Catalogues", description: "Let walk-in customers scan a counter QR to browse items not currently on display." }
      ],
      how_it_works: [
        { step: "1", title: "Join Early Access", description: "Share your product categories and rough item count using the request form below." },
        { step: "2", title: "Review Launch or Custom Scope", description: "Choose to wait for the self-serve release or discuss a custom catalogue built sooner." },
        { step: "3", title: "Organize & Preview", description: "Once live, add photos, descriptions, and prices and preview your /p/:slug page." },
        { step: "4", title: "Share One Clean Link", description: "Send your catalogue link on WhatsApp, social bios, or counter QR stands." }
      ],
      customization: "If you need a product catalogue right away — or want custom fields such as MOQ, size guides, dealer codes, or bulk inquiry flows — tell us your requirements and we can discuss a tailored build.",
      how_to_start: "Launching soon — request early access or custom catalogue development via the enquiry form.",
      faqs: [
        { q: "Is Digital Product Pages available right now?", a: "Not yet. It is currently in Coming Soon status. You can request early access notification or ask about a custom build if you need one sooner." },
        { q: "What will it cost when it launches?", a: "We have not finalized or published launch pricing yet. We will publish transparent flat pricing on release with no hidden commissions." },
        { q: "Will I be able to update prices and product photos myself?", a: "Yes. Like our Digital Visiting Cards, Product Pages are designed around simple self-serve editing inside your DigitalSlate dashboard." },
        { q: "Can I use a Digital Visiting Card in the meantime?", a: "Yes. Our #01 Digital Visiting Card is live today and already supports listing your core services and products at flat ₹20/mo." }
      ]
    },
    {
      key: "restaurant_menus",
      slug: "restaurant-digital-menus",
      featured_on_home: true,
      code: "#03",
      name: "Restaurant Digital Menus",
      tagline: "Let customers explore your menu with a simple QR scan",
      short_description: "Let customers explore your menu with a simple QR scan.",
      description: "Fast, appetizing mobile menus for restaurants, cafes, bakeries, and cloud kitchens hosted at /m/:slug.",
      seo_title: "Restaurant Digital Menus — DigitalSlate",
      seo_description: "Fast, mobile-friendly QR menus for restaurants, cafes, bakeries, and cloud kitchens. Coming soon on DigitalSlate — request early access or custom menu setup.",
      price_label: "Coming Soon",
      pricing_status: :upcoming,
      pricing_subtitle: "Transparent launch pricing will be published once Restaurant Digital Menus goes live.",
      pricing_included: [
        "Dedicated mobile menu link hosted at /m/:slug",
        "Printable table QR code layout",
        "Simple flat pricing model with no order commissions",
        "Free preview before publishing once launched"
      ],
      pricing_customization_note: "Need a digital menu tailored for your restaurant or multi-outlet cafe ahead of launch? Request customization to discuss scope and pricing.",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/m/:slug",
      accent: "#D97706",
      accent_secondary: "#0D9488",
      bg_soft: "#FFFBEB",
      icon: "menu",
      illustration: "restaurant_menu_3d",
      hero_intro: "Give diners a clean, readable menu right on their phone with a quick table QR scan — and update specials or prices without reprinting a single page.",
      overview: "Built specifically for food businesses, Restaurant Digital Menus organize dishes by category (Starters, Mains, Drinks, Desserts) with crisp typography, clear pricing, and dietary labels. Hosted at /m/:slug, menus load fast with zero app downloads or PDF pinch-zooming.",
      who_for: "Cafes, restaurants, bakeries, juice bars, caterers & food trucks",
      problem: "Printed menus tear, stain, and become outdated every time prices or daily specials change.",
      features: [
        { title: "Category Navigation", description: "Organized tabs for starters, mains, beverages, combos, and daily specials." },
        { title: "Table QR Code Ready", description: "Generate clean QR codes ready for acrylic table tents, walls, and takeaway flyers." },
        { title: "Dietary & Portion Labels", description: "Planned tags for veg, non-veg, spice level, chef specials, and serving sizes." },
        { title: "Instant Price & Availability Edits", description: "Update seasonal dishes or mark sold-out items quickly without reprinting menus." },
        { title: "No Pinch-to-Zoom PDFs", description: "Responsive mobile typography ensures every dish name and price reads comfortably." },
        { title: "Direct Counter & WhatsApp Sharing", description: "Share the same menu link with takeaway and catering customers over chat." }
      ],
      benefits: [
        "Instant price & item updates without reprinting",
        "Clean mobile layout organized by category",
        "Eco-friendly table QR scanning for guests"
      ],
      benefits_split: {
        business: [
          "Cut recurring menu reprint costs whenever ingredient prices or specials change.",
          "Reduce wait time during busy hours by putting menus at every table immediately.",
          "Keep brand presentation crisp, hygienic, and effortless to maintain."
        ],
        customer: [
          "Scan once and browse a readable, fast-loading menu without downloading an app.",
          "Quickly jump between food categories and check dietary indicators.",
          "View up-to-date prices and specials before ordering."
        ]
      },
      use_cases: [
        { title: "Dine-In Table Stands", description: "Place scannable QR stands on dining tables and outdoor seating." },
        { title: "Daily Specials on WhatsApp", description: "Send your live menu link to regular customers when announcing weekend specials." },
        { title: "Catering & Event Menus", description: "Share curated food package links cleanly with event and party clients." }
      ],
      how_it_works: [
        { step: "1", title: "Request Early Access", description: "Let us know your menu categories, dish count, or table QR requirements." },
        { step: "2", title: "Choose Launch or Custom Setup", description: "Wait for our self-serve release or request an early custom build tailored to your venue." },
        { step: "3", title: "Add Dishes & Categories", description: "Once live, enter dishes, pricing, descriptions, and optional labels." },
        { step: "4", title: "Print QR & Serve", description: "Place your /m/:slug QR code at tables and counters so guests can scan immediately." }
      ],
      customization: "Need multilingual menus, branch-specific menus, custom food photography layouts, or branded table QR stand artwork? Request customization below and we'll review your scope.",
      how_to_start: "Launching soon — tell us your menu structure if you'd like a custom menu built earlier.",
      faqs: [
        { q: "Can I launch a Restaurant Digital Menu today?", a: "The self-serve Restaurant Digital Menus tool is currently Coming Soon. You can request early access or contact us for a custom menu build." },
        { q: "How much will Restaurant Digital Menus cost?", a: "Launch pricing is not yet published. We will share honest, flat-rate pricing before release with zero commissions per order." },
        { q: "Do guests need to download an app to scan the menu?", a: "No. Scanning the QR code with any phone camera opens the menu directly in the browser." },
        { q: "Will it work for small cafes and cloud kitchens too?", a: "Yes. It is designed for independent cafes, bakeries, juice bars, food trucks, cloud kitchens, and full-service restaurants alike." }
      ]
    },
    {
      key: "custom_solutions",
      slug: "custom-solutions",
      featured_on_home: true,
      code: "#04",
      name: "Custom Digital Solutions",
      tagline: "Tailored digital products built around your exact workflow",
      short_description: "Turn your business ideas into customized digital solutions.",
      description: "Need a unique QR workflow, vehicle parking privacy tag, custom card layout, or tailored business tool? We build to match your scope and budget.",
      seo_title: "Custom Digital Solutions — DigitalSlate",
      seo_description: "Customize existing DigitalSlate products, request additional features, or build a tailored digital tool scoped honestly to your business requirements.",
      price_label: "Custom Scope",
      pricing_status: :custom,
      pricing_subtitle: "Pricing depends on the requested functionality, complexity, and project scope.",
      pricing_included: [
        "Requirement discussion before any work or payment begins",
        "Tailored scope breakdown with clear deliverables",
        "Modifications to existing DigitalSlate tools or new custom builds",
        "Clean, mobile-first, security-focused implementation"
      ],
      pricing_customization_note: "Share your goals and approximate timeline first — we'll outline options and honest pricing before you decide to proceed.",
      status: :custom,
      availability_label: "Available by Enquiry",
      route_prefix: nil,
      accent: "#0F172A",
      accent_secondary: "#2563EB",
      bg_soft: "#F1F5F9",
      icon: "sparkles",
      illustration: "custom_workspace_3d",
      hero_intro: "Have a unique idea, a specialized QR workflow, or extra features you wish an existing DigitalSlate tool had? We work directly with you to scope and build practical solutions.",
      overview: "DigitalSlate isn't locked into rigid templates. Whether you want to extend our Digital Visiting Card with custom sections, roll out branded tools across a team, create a privacy-first QR contact tag for parked vehicles, or validate a brand-new digital tool idea, you can discuss your requirements directly with us.",
      who_for: "Growing businesses, housing societies, vehicle owners, agencies & teams",
      problem: "Off-the-shelf apps often miss the specific features, privacy controls, or branding your workflow requires.",
      features: [
        { title: "Extend Existing Products", description: "Add bespoke fields, branding rules, themes, or custom export workflows to current DigitalSlate tools." },
        { title: "Custom QR & Privacy Workflows", description: "Build specialized QR flows such as vehicle parking contact tags that protect personal phone numbers." },
        { title: "Team & Multi-Card Rollouts", description: "Standardized digital visiting cards and identity hubs configured consistently across departments." },
        { title: "New Feature Suggestions", description: "Suggest ideas that would make our platform more useful — real customer feedback guides our roadmap." },
        { title: "Security & Privacy First", description: "Built with safe input handling, least-privilege data isolation, and responsive mobile standards." },
        { title: "Upfront Scope Discussion", description: "Discuss goals, constraints, and pricing clearly before deciding whether to move forward." }
      ],
      benefits: [
        "Extend existing DigitalSlate products with custom features",
        "Scope and pricing matched to your budget",
        "Direct feedback loop — suggest ideas and improvements"
      ],
      benefits_split: {
        business: [
          "Get exact functionality fitted to your operations instead of forcing workarounds.",
          "Avoid paying for bloated agency suites when you need one focused, reliable tool.",
          "Collaborate directly on scope, priorities, and iterative improvements."
        ],
        customer: [
          "Interact with simpler, clearer digital experiences tailored to the task at hand.",
          "Better privacy controls — for example, masked contact requests on parking QR tags.",
          "Fast, lightweight mobile pages that work seamlessly without installing apps."
        ]
      },
      use_cases: [
        { title: "Vehicle Parking Privacy QR Tags", description: "Let someone notify a vehicle owner if a car or bike is blocked without exposing a personal phone number." },
        { title: "Branded Team Digital Cards", description: "Roll out consistent, centrally managed digital visiting cards across sales and support teams." },
        { title: "Custom Inquiry & Booking Pages", description: "Build focused landing pages, quote forms, or lightweight catalogue flows tailored to your niche." }
      ],
      how_it_works: [
        { step: "1", title: "Share Your Idea", description: "Use the Request Customization form to briefly describe what you're trying to achieve." },
        { step: "2", title: "Discuss Requirements", description: "We review the details and discuss practical options, trade-offs, and scope with you." },
        { step: "3", title: "Review Proposal & Pricing", description: "Receive clear scope-based pricing and timeline expectations before proceeding." },
        { step: "4", title: "Build, Preview & Deliver", description: "Test the solution thoroughly on mobile and desktop before going live." }
      ],
      customization: "Every custom request starts with a straightforward conversation. Existing products can be adapted, new features can be requested, and completely fresh ideas are welcome.",
      how_to_start: "Send us your idea through the Request Customization form below and we'll follow up.",
      faqs: [
        { q: "Can you customize an existing DigitalSlate product like Visiting Cards?", a: "Yes. We can extend existing tools with custom layouts, additional fields, branding rules, or team management workflows." },
        { q: "How is pricing determined for custom digital solutions?", a: "Pricing depends on the requested functionality, complexity, and overall project scope. We discuss your requirements and share an honest estimate before you commit." },
        { q: "What if I just want to suggest a feature idea?", a: "Feature suggestions are always welcome! Choose 'Suggest a New Feature' in the enquiry form below and tell us what would help your workflow." },
        { q: "Do I have to commit before discussing my requirements?", a: "No. Submitting an enquiry simply starts a discussion so you can evaluate feasibility and scope before proceeding." }
      ]
    },
    {
      key: "business_pages",
      slug: "business-pages",
      featured_on_home: false,
      code: "#05",
      name: "Business Pages",
      tagline: "A crisp online presence with services, hours, contacts & socials",
      short_description: "Give your business a clean, mobile-first profile page online.",
      description: "Clean single-page business profiles with overview, services, gallery, business hours, location map, and verified social links.",
      seo_title: "Business Pages — DigitalSlate",
      seo_description: "Single-page business profiles with services, hours, directions, and verified social links. Coming soon on DigitalSlate.",
      price_label: "Coming Soon",
      pricing_status: :upcoming,
      pricing_subtitle: "Transparent launch pricing will be published when Business Pages goes live.",
      pricing_included: [
        "Dedicated shareable business page at /b/:slug",
        "Overview, services, hours, map & social sections",
        "Free live preview prior to activation once launched"
      ],
      pricing_customization_note: "Need a clean business profile page sooner? Request a custom page tailored to your business.",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/b/:slug",
      accent: "#4F46E5",
      accent_secondary: "#2563EB",
      bg_soft: "#EEF2FF",
      icon: "building",
      illustration: "business_page_3d",
      hero_intro: "Launch a trustworthy, mobile-first business profile with your services, operating hours, location map, and inquiry buttons — without maintaining a heavy website.",
      overview: "Business Pages expand beyond a visiting card with fuller storytelling, service descriptions, galleries, operating hours, and verified contact channels hosted at /b/:slug.",
      who_for: "Local service providers, clinics, studios, coaching centers & startups",
      problem: "Full websites are expensive to build and maintain when you only need a trustworthy, mobile-first page.",
      features: [
        { title: "Business Overview & Story", description: "Highlight what you do, who you serve, and why customers choose you." },
        { title: "Services & Operating Hours", description: "Show organized service cards alongside clear daily hours and holiday notes." },
        { title: "Location & Direct Contact", description: "Pair Google Maps directions with one-tap Call, Email, and WhatsApp links." }
      ],
      benefits: [
        "Professional web presence ready in minutes",
        "Clear service list, hours, directions & inquiry buttons",
        "Zero complex hosting or maintenance headaches"
      ],
      benefits_split: {
        business: [
          "Establish a reliable online link for Google Business Profiles and directories.",
          "Avoid technical upkeep, plugins, and expensive web retainers."
        ],
        customer: [
          "Find hours, location, services, and contact methods on one clean page.",
          "Fast mobile browsing with clear layout and no clutter."
        ]
      },
      use_cases: [
        { title: "Google Business Profile Link", description: "Use your /b/:slug page as a clean, trustworthy website link on Maps listings." },
        { title: "Lead Introductions", description: "Share complete business background with prospective clients in one tap." }
      ],
      how_it_works: [
        { step: "1", title: "Join Early Access", description: "Send us your requirements to get notified when Business Pages launches." },
        { step: "2", title: "Build & Preview", description: "Once live, add services, hours, location, and contact links and preview free." },
        { step: "3", title: "Publish & Share", description: "Share your /b/:slug link across listings, chats, and social profiles." }
      ],
      customization: "Need a tailored business landing page sooner? Submit a customization enquiry and we'll discuss scope and options.",
      how_to_start: "Launching soon — start with a Digital Visiting Card today or request a custom Business Page.",
      faqs: [
        { q: "Is Business Pages available today?", a: "It is currently Coming Soon. Our #01 Digital Visiting Card is live today and already supports business descriptions, hours, services, and links." },
        { q: "What will it cost?", a: "Pricing will be finalized and published transparently at launch." }
      ]
    },
    {
      key: "event_invites",
      slug: "event-invites",
      featured_on_home: false,
      code: "#06",
      name: "Event Invites & More",
      tagline: "Shareable invites, resumes & simple invoices — coming ahead",
      short_description: "Simple shareable digital invites, resumes, and lightweight tools.",
      description: "Modular tools for digital invitations (/e/:slug), single-page resumes, and straightforward flat-priced invoicing.",
      seo_title: "Event Invites & More — DigitalSlate",
      seo_description: "Digital invitations, single-page resumes, and simple flat-priced tools on the DigitalSlate roadmap.",
      price_label: "Coming Soon",
      pricing_status: :upcoming,
      pricing_subtitle: "Simple flat pricing will be announced when each tool launches.",
      pricing_included: [
        "Mobile-first shareable links for events (/e/:slug)",
        "Clean printable and shareable layouts",
        "Zero auto-renewals or hidden fees"
      ],
      pricing_customization_note: "Need a custom digital invite or micro-tool ahead of schedule? Tell us what you're planning.",
      status: :coming_soon,
      availability_label: "Coming Soon",
      route_prefix: "/e/:slug",
      accent: "#DB2777",
      accent_secondary: "#2563EB",
      bg_soft: "#FDF2F8",
      icon: "calendar",
      illustration: "event_invite_3d",
      hero_intro: "Clean, modular tools for everyday milestones — from shareable event invitations to single-page resumes and straightforward digital bills.",
      overview: "Part of the DigitalSlate roadmap, these focused tools bring the same honest, mobile-first approach to families, event organizers, students, and freelancers.",
      who_for: "Families, event planners, students, freelancers & small offices",
      problem: "Simple everyday digital tasks shouldn't require bloated subscriptions or complicated design software.",
      features: [
        { title: "Shareable Event Links", description: "Send clean digital invitations with date, venue map, and schedule details." },
        { title: "Lightweight Resumes", description: "Planned single-page profile resumes ready to share online or print cleanly." },
        { title: "Simple Digital Invoices", description: "Planned straightforward billing layouts built for freelancers and small shops." }
      ],
      benefits: [
        "Shareable mobile-first links and printable layouts",
        "Transparent flat pricing with zero auto-debit",
        "Built on the same reliable DigitalSlate account"
      ],
      benefits_split: {
        business: [
          "Eliminate heavy software subscriptions for occasional digital tasks.",
          "Manage tools cleanly from one DigitalSlate account as they launch."
        ],
        customer: [
          "Open invites with event timings and venue directions in one tap.",
          "Read clean, well-formatted documents on any phone."
        ]
      },
      use_cases: [
        { title: "Store Openings & Workshops", description: "Share event schedules and venue maps cleanly over WhatsApp." },
        { title: "Family Celebrations", description: "Create inclusive, readable invitations guests can revisit anytime." }
      ],
      how_it_works: [
        { step: "1", title: "Share Your Interest", description: "Let us know which upcoming tool matters most to you." },
        { step: "2", title: "Review Launch Release", description: "We'll announce availability and transparent pricing as each tool ships." },
        { step: "3", title: "Create & Share", description: "Customize, preview free, and share your link with guests or clients." }
      ],
      customization: "Have a specific event invite or lightweight utility in mind? Share it through the request form and we'll discuss options.",
      how_to_start: "On our roadmap — share feature requests anytime via the form below.",
      faqs: [
        { q: "When will Event Invites & More launch?", a: "These tools are currently on our roadmap. You can request early access or suggest features using the enquiry form." },
        { q: "Are prices already set?", a: "Not yet. Final flat pricing will be published honestly when each tool is ready." }
      ]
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

    def featured_home
      PRODUCTS.select { |p| p[:featured_on_home] }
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

    def find_by_slug(slug)
      clean = slug.to_s.strip.downcase
      PRODUCTS.find { |p| p[:slug] == clean }
    end

    # Returns live configured price label directly from the underlying model when available.
    def configured_price_label(product)
      return VisitingCard::MONTHLY_PRICE_DISPLAY if product[:key] == "visiting_cards" && defined?(VisitingCard::MONTHLY_PRICE_DISPLAY)

      product[:price_label]
    end

    def icon_paths(key)
      ICONS[key.to_s] || ICONS["card"]
    end
  end
end
