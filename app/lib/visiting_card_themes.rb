# frozen_string_literal: true

# Modular registry of DigitalSlate Visiting Card themes.
# Themes control presentation ONLY (layout, typography, surface, motion effects,
# decorative geometry, palette defaults). User data lives strictly on VisitingCard.
#
# Categories (114 unique themes total):
#   - 3d_interactive       (26 themes)
#   - modern_professional  (21 themes — includes legacy "emerald" & "minimal")
#   - creative_artistic    (16 themes)
#   - industry_profession  (35 themes — includes 9 bespoke 3D/broadcast/royal showcase themes)
#   - simple_traditional   (16 themes — includes original legacy "slate")
module VisitingCardThemes
  CATEGORIES = {
    "all" => { label: "All Themes", short: "All", description: "Browse all 114 handcrafted visiting card themes." },
    "3d_interactive" => { label: "3D & Interactive", short: "3D & Interactive", description: "3D flip cards, mouse tilt, holographic foil, floating geometry & parallax." },
    "modern_professional" => { label: "Modern & Professional", short: "Modern & Pro", description: "Bento grids, executive profiles, dark mode, minimal & corporate layouts." },
    "creative_artistic" => { label: "Creative & Artistic", short: "Creative", description: "Neon pulses, aurora gradients, brutalist accents & bold display typography." },
    "industry_profession" => { label: "Industry & Profession", short: "By Profession", description: "Tailored aesthetics for tech, healthcare, law, architecture, retail & more." },
    "simple_traditional" => { label: "Simple & Traditional", short: "Simple & Classic", description: "Timeless print-inspired visiting cards, clean contact sheets & original DigitalSlate." }
  }.freeze

  SHOWCASE_LAYOUTS = %w[
    showcase_aero showcase_medical showcase_teacher showcase_professor
    showcase_sales showcase_manager showcase_engineer showcase_sports
    showcase_royal_king
  ].freeze

  # Dynamic sports disciplines detected from existing VisitingCard text fields
  # (professional_title, designation, business_category, tagline, bio, services).
  SPORTS_DISCIPLINES = {
    "cricket" => {
      label: "CRICKET",
      keywords: %w[cricket cricketer batsman bowler wicketkeeper all-rounder ipl]
    },
    "football" => {
      label: "FOOTBALL",
      keywords: %w[football footballer soccer striker goalkeeper midfielder futsal]
    },
    "basketball" => {
      label: "BASKETBALL",
      keywords: %w[basketball hoop dunk court cager]
    },
    "tennis" => {
      label: "TENNIS",
      keywords: ["tennis", "table tennis", "ping pong", "squash", "padel", "racket sport"]
    },
    "badminton" => {
      label: "BADMINTON",
      keywords: %w[badminton shuttlecock smasher]
    },
    "physiotherapy" => {
      label: "SPORTS PHYSIO",
      keywords: ["physiotherapist", "physiotherapy", "sports physio", "rehab", "sports rehab", "injury recovery", "physical therapy", "kinesiology"]
    },
    "fitness" => {
      label: "FITNESS PRO",
      keywords: ["fitness", "gym", "strength", "conditioning", "personal trainer", "gym instructor", "crossfit", "bodybuilding", "calisthenics", "hypertrophy", "powerlifting", "zumba", "pilates"]
    },
    "athletics" => {
      label: "ATHLETICS",
      keywords: ["athletics", "athlete", "track", "marathon", "runner", "sprinter", "swimming", "swimmer", "cycling", "triathlon", "boxing", "mma", "wrestling", "martial arts", "karate", "taekwondo", "kabaddi", "hockey", "volleyball", "golf"]
    },
    "coaching" => {
      label: "SPORTS COACH",
      keywords: ["coach", "academy", "trainer", "instructor", "head coach", "sports academy", "training camp", "mentor"]
    },
    "management" => {
      label: "SPORTS MGMT",
      keywords: ["sports manager", "event organizer", "tournament", "league", "sports management", "team manager", "sports event", "agent", "promoter"]
    },
    "general" => {
      label: "SPORTS PRO",
      keywords: []
    }
  }.freeze

  VALID_LAYOUTS = (%w[
    classic bento split_diagonal floating_glass editorial terminal
    flip_3d sidebar_stripe arch_portrait ticket_stub polaroid
    compact_horizontal spotlight_hero receipt_ledger ribbon_banner layered_stack
  ] + SHOWCASE_LAYOUTS).freeze

  # Dynamic engineering disciplines detected from existing VisitingCard text fields
  # (professional_title, designation, business_category, tagline, bio, services).
  ENGINEERING_STREAMS = {
    "aerospace" => {
      label: "Aerospace Engineering",
      code: "AERO // MACH",
      primary: "#070E22",
      accent: "#38BDF8",
      secondary: "#FB923C",
      keywords: [
        "aerospace", "aeronautical", "avionics", "aircraft", "aviation",
        "propulsion", "rocket", "satellite", "spacecraft", "drone", "uav",
        "aerodynamics", "flight test", "airframe", "astro"
      ]
    },
    "automotive" => {
      label: "Automotive Engineering",
      code: "AUTO // DRIVE",
      primary: "#111113",
      accent: "#EF4444",
      secondary: "#CBD5E1",
      keywords: [
        "automotive", "automobile", "powertrain", "electric vehicle", "ev engineer",
        "chassis", "motorsport", "suspension", "vehicle dynamics", "engine design",
        "mechatronics", "drivetrain", "adas", "hybrid vehicle"
      ]
    },
    "chemical" => {
      label: "Chemical Engineering",
      code: "CHEM // PROC",
      primary: "#0F1B2D",
      accent: "#14B8A6",
      secondary: "#38BDF8",
      keywords: [
        "chemical", "petrochemical", "refinery", "process engineer", "polymer",
        "distillation", "metallurgy", "materials science", "material science",
        "pharmaceutical", "biochemical", "reaction engineering", "catalyst", "formulation"
      ]
    },
    "electronics" => {
      label: "Electronics & Embedded",
      code: "ECE // CHIP",
      primary: "#071A14",
      accent: "#34D399",
      secondary: "#FBBF24",
      keywords: [
        "electronics", "embedded", "vlsi", "pcb", "iot", "firmware",
        "microcontroller", "fpga", "semiconductor", "telecom", "telecommunication",
        "rf engineer", "signal processing", "ece", "microchip", "hardware engineer",
        "verilog", "asic", "sensor"
      ]
    },
    "electrical" => {
      label: "Electrical & Power",
      code: "EEE // GRID",
      primary: "#0C1A30",
      accent: "#FACC15",
      secondary: "#38BDF8",
      keywords: [
        "electrical", "power systems", "substation", "switchgear", "transformer",
        "high voltage", "plc", "scada", "smart grid", "power electronics",
        "instrumentation", "control systems", "electrification", "mep electrical", "eee"
      ]
    },
    "civil" => {
      label: "Civil & Structural",
      code: "CIVIL // CAD",
      primary: "#1E293B",
      accent: "#EAB308",
      secondary: "#38BDF8",
      keywords: [
        "civil", "structural", "construction", "geotechnical", "highway",
        "bridge", "surveying", "surveyor", "infrastructure", "concrete", "bim",
        "urban planning", "quantity surveyor", "site engineer", "water resources", "geotech"
      ]
    },
    "mechanical" => {
      label: "Mechanical Engineering",
      code: "MECH // DYN",
      primary: "#18181B",
      accent: "#F59E0B",
      secondary: "#CBD5E1",
      keywords: [
        "mechanical", "mech", "hvac", "thermal", "solidworks", "ansys",
        "manufacturing", "robotics", "piping", "cnc", "thermodynamics",
        "hydraulics", "turbine", "production engineer", "industrial engineer", "tool design"
      ]
    },
    "software" => {
      label: "Software & IT",
      code: "DEV // SYS",
      primary: "#0B1120",
      accent: "#22D3EE",
      secondary: "#10B981",
      keywords: [
        "software", "developer", "full-stack", "fullstack", "frontend", "front-end",
        "backend", "back-end", "devops", "cloud", "data engineer", "machine learning",
        "ai engineer", "cybersecurity", "programmer", "coder", "web engineer",
        "mobile engineer", "sde", "sre", "qa engineer", "it engineer",
        "information technology", "computer science", "systems engineer",
        "platform engineer", "kubernetes", "ruby on rails", "python", "golang", "reactjs"
      ]
    },
    "general" => {
      label: "Engineering",
      code: "ENG // SPEC",
      primary: "#0F172A",
      accent: "#38BDF8",
      secondary: "#94A3B8",
      keywords: []
    }
  }.freeze

  VALID_EFFECTS = %w[
    none tilt_3d holo_foil aurora_drift floating_orbs rotating_ring
    particles cube_float parallax_layers neon_pulse shimmer_wave
    grid_perspective morph_blob scanline_glow flip_auto ripple_hover
  ].freeze

  VALID_FONTS = %w[jakarta serif_lux grotesk mono display editorial rounded classic].freeze
  VALID_SURFACES = %w[light dark glass_dark glass_light cream metal paper gradient].freeze
  VALID_AVATARS = %w[rounded circle hex diamond squircle arch sharp].freeze
  VALID_BTNS = %w[pill rounded sharp outline glass shadow_brutal soft_neumo glow].freeze
  VALID_PATTERNS = %w[none dots grid diagonal circuit waves hex_mesh noise blueprint stripes].freeze

  DEFAULTS = {
    layout: "classic",
    effect: "none",
    font: "jakarta",
    surface: "light",
    avatar: "rounded",
    btn: "rounded",
    pattern: "none",
    secondary: "#0D9488",
    badge: nil,
    legacy: false,
    featured: false
  }.freeze

  RAW_THEMES = [
    # =========================================================================
    # A. 3D & INTERACTIVE THEMES (26)
    # =========================================================================
    {
      id: "holo-prism",
      name: "Holo Prism 3D",
      category: "3d_interactive",
      description: "Iridescent rainbow foil sheen with interactive 3D tilt and specular glare.",
      primary: "#0F172A", accent: "#38BDF8", secondary: "#A855F7",
      layout: "floating_glass", effect: "holo_foil", font: "grotesk", surface: "glass_dark",
      avatar: "squircle", btn: "glass", pattern: "dots", badge: "HOLO 3D", featured: true,
      keywords: "holographic prism rainbow foil 3d tilt glass iridescent"
    },
    {
      id: "obsidian-flip",
      name: "Obsidian Flip Deck",
      category: "3d_interactive",
      description: "True two-sided 3D flip card — tap to reveal contacts & QR code.",
      primary: "#0B0F19", accent: "#3B82F6", secondary: "#14B8A6",
      layout: "flip_3d", effect: "flip_auto", font: "grotesk", surface: "dark",
      avatar: "circle", btn: "glow", pattern: "grid", badge: "FLIP 3D", featured: true,
      keywords: "flip rotate two-sided front back 3d dark interactive"
    },
    {
      id: "aurora-tilt",
      name: "Aurora Mesh Tilt",
      category: "3d_interactive",
      description: "Morphing northern-lights mesh gradient over a smooth 3D tilting frame.",
      primary: "#090D1A", accent: "#22D3EE", secondary: "#818CF8",
      layout: "spotlight_hero", effect: "aurora_drift", font: "jakarta", surface: "glass_dark",
      avatar: "circle", btn: "glass", pattern: "none", badge: "AURORA", featured: true,
      keywords: "aurora northern lights gradient tilt glass 3d animated"
    },
    {
      id: "cyber-cube-3d",
      name: "Isometric Cube Space",
      category: "3d_interactive",
      description: "Floating isometric CSS 3D cubes orbiting a crisp translucent identity panel.",
      primary: "#111827", accent: "#06B6D4", secondary: "#6366F1",
      layout: "layered_stack", effect: "cube_float", font: "grotesk", surface: "dark",
      avatar: "hex", btn: "outline", pattern: "hex_mesh", badge: "CUBE 3D",
      keywords: "cube geometric isometric floating 3d space tech"
    },
    {
      id: "frosted-orb-3d",
      name: "Liquid Orb Glass",
      category: "3d_interactive",
      description: "Multi-layered frosted glass card floating above gently drifting luminous orbs.",
      primary: "#1E1B4B", accent: "#EC4899", secondary: "#6366F1",
      layout: "floating_glass", effect: "floating_orbs", font: "rounded", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "none", badge: "GLASS 3D",
      keywords: "liquid orbs glassmorphism frosted blur floating bubble 3d"
    },
    {
      id: "stellar-particles",
      name: "Starfield Drift",
      category: "3d_interactive",
      description: "Deep-space dark card illuminated by softly ascending starlight particles.",
      primary: "#050712", accent: "#F59E0B", secondary: "#60A5FA",
      layout: "spotlight_hero", effect: "particles", font: "grotesk", surface: "dark",
      avatar: "diamond", btn: "glass", pattern: "noise", badge: "PARTICLES", featured: true,
      keywords: "particles stars space galaxy night drift animated 3d"
    },
    {
      id: "parallax-layers",
      name: "Depth Layer Parallax",
      category: "3d_interactive",
      description: "Offset stacked planes that shift at different depths as you move.",
      primary: "#18181B", accent: "#10B981", secondary: "#34D399",
      layout: "layered_stack", effect: "parallax_layers", font: "jakarta", surface: "dark",
      avatar: "rounded", btn: "rounded", pattern: "dots", badge: "PARALLAX",
      keywords: "parallax depth stack layered perspective 3d motion"
    },
    {
      id: "orbital-halo",
      name: "Orbital Ring Halo",
      category: "3d_interactive",
      description: "Spinning conic-gradient energy ring framing your avatar in 3D depth.",
      primary: "#0F172A", accent: "#6366F1", secondary: "#06B6D4",
      layout: "spotlight_hero", effect: "rotating_ring", font: "grotesk", surface: "dark",
      avatar: "circle", btn: "glow", pattern: "grid", badge: "ORBIT",
      keywords: "orbit rotating ring halo glow spinner 3d avatar"
    },
    {
      id: "vapor-grid-3d",
      name: "Synthwave Horizon",
      category: "3d_interactive",
      description: "Animated 3D perspective floor grid gliding beneath electric sunset tones.",
      primary: "#19072B", accent: "#F43F5E", secondary: "#06B6D4",
      layout: "split_diagonal", effect: "grid_perspective", font: "display", surface: "dark",
      avatar: "hex", btn: "glow", pattern: "grid", badge: "GRID 3D",
      keywords: "synthwave retrowave horizon grid perspective 3d vaporwave"
    },
    {
      id: "opal-flip-light",
      name: "Opal Pearl Flip",
      category: "3d_interactive",
      description: "Bright pearlescent flip card with soft holographic shimmer on both sides.",
      primary: "#312E81", accent: "#8B5CF6", secondary: "#14B8A6",
      layout: "flip_3d", effect: "holo_foil", font: "serif_lux", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "none", badge: "OPAL FLIP",
      keywords: "pearl opal light flip 3d two-sided shimmer"
    },
    {
      id: "cobalt-kinetic",
      name: "Cobalt Kinetic Tilt",
      category: "3d_interactive",
      description: "Electric cobalt bento interface reacting smoothly to pointer inclination.",
      primary: "#0B1120", accent: "#2563EB", secondary: "#38BDF8",
      layout: "bento", effect: "tilt_3d", font: "jakarta", surface: "dark",
      avatar: "squircle", btn: "rounded", pattern: "dots", badge: "KINETIC",
      keywords: "bento cobalt kinetic tilt interactive 3d blue"
    },
    {
      id: "titanium-sheen",
      name: "Titanium Foil Sweep",
      category: "3d_interactive",
      description: "Brushed metallic card crossed by a periodic diagonal specular light sweep.",
      primary: "#1F2937", accent: "#94A3B8", secondary: "#E2E8F0",
      layout: "compact_horizontal", effect: "shimmer_wave", font: "grotesk", surface: "metal",
      avatar: "rounded", btn: "outline", pattern: "diagonal", badge: "METALLIC",
      keywords: "titanium silver metal brushed shimmer luxury foil 3d"
    },
    {
      id: "gold-bullion-flip",
      name: "Gold Bullion 3D Flip",
      category: "3d_interactive",
      description: "Luxury obsidian and champagne-gold double-sided flip card with shimmer.",
      primary: "#11100E", accent: "#D4AF37", secondary: "#F5D06F",
      layout: "flip_3d", effect: "shimmer_wave", font: "serif_lux", surface: "dark",
      avatar: "diamond", btn: "outline", pattern: "diagonal", badge: "GOLD FLIP",
      keywords: "gold luxury black flip 3d metallic vip executive"
    },
    {
      id: "morph-amber",
      name: "Amber Morph 3D",
      category: "3d_interactive",
      description: "Organic liquid-shape backdrop morphing behind crisp frosted action tiles.",
      primary: "#451A03", accent: "#F59E0B", secondary: "#FB7185",
      layout: "floating_glass", effect: "morph_blob", font: "rounded", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "none", badge: "MORPH",
      keywords: "blob morph organic warm amber glass floating 3d"
    },
    {
      id: "emerald-radar",
      name: "Emerald Pulse Radar",
      category: "3d_interactive",
      description: "Concentric sonar rings radiating smoothly from the central identity badge.",
      primary: "#022C22", accent: "#10B981", secondary: "#2DD4BF",
      layout: "spotlight_hero", effect: "ripple_hover", font: "jakarta", surface: "dark",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "PULSE 3D",
      keywords: "pulse radar ripple sonar emerald green animated"
    },
    {
      id: "neon-vault-3d",
      name: "Neon Glass Vault",
      category: "3d_interactive",
      description: "High-voltage dual-neon rim glow paired with interactive 3D tilt depth.",
      primary: "#09090B", accent: "#22D3EE", secondary: "#E879F9",
      layout: "bento", effect: "neon_pulse", font: "mono", surface: "glass_dark",
      avatar: "hex", btn: "glow", pattern: "grid", badge: "NEON 3D",
      keywords: "neon cyber vault glow bento tilt 3d"
    },
    {
      id: "rose-quartz-tilt",
      name: "Rose Quartz Glass",
      category: "3d_interactive",
      description: "Soft rose-to-lavender translucent glass card with delicate tilt reflection.",
      primary: "#4C0519", accent: "#FB7185", secondary: "#C084FC",
      layout: "arch_portrait", effect: "tilt_3d", font: "editorial", surface: "glass_light",
      avatar: "arch", btn: "pill", pattern: "none", badge: "QUARTZ 3D",
      keywords: "rose quartz pink glass arch soft tilt luxury 3d"
    },
    {
      id: "aero-ticket-3d",
      name: "Boarding Pass 3D",
      category: "3d_interactive",
      description: "Perforated VIP pass layout with holographic foil strip and tilt effect.",
      primary: "#0C4A6E", accent: "#0EA5E9", secondary: "#38BDF8",
      layout: "ticket_stub", effect: "holo_foil", font: "grotesk", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "diagonal", badge: "PASS 3D",
      keywords: "ticket pass boarding holo foil perforation tilt 3d"
    },
    {
      id: "matrix-tilt-3d",
      name: "Terminal Matrix 3D",
      category: "3d_interactive",
      description: "Subtle CRT scanlines, phosphor green glow, and responsive 3D perspective.",
      primary: "#02140B", accent: "#22C55E", secondary: "#4ADE80",
      layout: "terminal", effect: "scanline_glow", font: "mono", surface: "dark",
      avatar: "sharp", btn: "sharp", pattern: "grid", badge: "CRT 3D",
      keywords: "matrix terminal scanline hacker phosphor green 3d"
    },
    {
      id: "prism-polaroid",
      name: "Float Polaroid 3D",
      category: "3d_interactive",
      description: "Tilting gallery instant-frame hovering above ambient drifting color orbs.",
      primary: "#1E293B", accent: "#F97316", secondary: "#EC4899",
      layout: "polaroid", effect: "floating_orbs", font: "display", surface: "cream",
      avatar: "rounded", btn: "pill", pattern: "dots", badge: "GALLERY",
      keywords: "polaroid photo frame float orbs gallery 3d"
    },
    {
      id: "obsidian-diagonal",
      name: "Blade Split 3D",
      category: "3d_interactive",
      description: "Sharp diagonal razor-split header with floating parallax offset shadow.",
      primary: "#0A0A0A", accent: "#EF4444", secondary: "#F97316",
      layout: "split_diagonal", effect: "parallax_layers", font: "grotesk", surface: "dark",
      avatar: "diamond", btn: "sharp", pattern: "diagonal", badge: "BLADE 3D",
      keywords: "split diagonal sharp red black parallax 3d bold"
    },
    {
      id: "glacial-crystal",
      name: "Glacial Crystal 3D",
      category: "3d_interactive",
      description: "Arctic icy glass layers with crystalline sparkle particles and cool tilt.",
      primary: "#0F2942", accent: "#38BDF8", secondary: "#E0F2FE",
      layout: "floating_glass", effect: "particles", font: "jakarta", surface: "glass_light",
      avatar: "diamond", btn: "glass", pattern: "hex_mesh", badge: "CRYSTAL",
      keywords: "ice crystal glacial frosted arctic glass particles 3d"
    },
    {
      id: "solar-orbit-flip",
      name: "Solar Orbit Flip",
      category: "3d_interactive",
      description: "Double-sided flip card with warm solar corona rotating ring on the front.",
      primary: "#1C1917", accent: "#F97316", secondary: "#FACC15",
      layout: "flip_3d", effect: "rotating_ring", font: "display", surface: "dark",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "SOLAR",
      keywords: "solar sun orange flip ring rotating 3d interactive"
    },
    {
      id: "chrome-ripple",
      name: "Chrome Ripple",
      category: "3d_interactive",
      description: "Sculpted liquid-chrome silver card with soft expanding pulse rings.",
      primary: "#27272A", accent: "#71717A", secondary: "#E4E4E7",
      layout: "ribbon_banner", effect: "ripple_hover", font: "grotesk", surface: "metal",
      avatar: "circle", btn: "soft_neumo", pattern: "noise", badge: "CHROME",
      keywords: "chrome silver ripple metallic neumo 3d"
    },
    {
      id: "violet-cube-bento",
      name: "Violet Cube Bento",
      category: "3d_interactive",
      description: "Modular bento tiles paired with floating 3D violet geometric prisms.",
      primary: "#1E1038", accent: "#8B5CF6", secondary: "#EC4899",
      layout: "bento", effect: "cube_float", font: "grotesk", surface: "dark",
      avatar: "squircle", btn: "glass", pattern: "hex_mesh", badge: "BENTO 3D",
      keywords: "violet purple cube bento modular 3d"
    },
    {
      id: "horizon-wave-glass",
      name: "Mirage Glass Stack",
      category: "3d_interactive",
      description: "Stacked frosted layers drifting gently across an animated teal horizon.",
      primary: "#042F2E", accent: "#14B8A6", secondary: "#38BDF8",
      layout: "layered_stack", effect: "aurora_drift", font: "rounded", surface: "glass_dark",
      avatar: "squircle", btn: "glass", pattern: "waves", badge: "MIRAGE",
      keywords: "mirage teal aurora stacked glass layers 3d"
    },

    # =========================================================================
    # B. MODERN & PROFESSIONAL THEMES (21 — includes legacy emerald & minimal)
    # =========================================================================
    {
      id: "emerald",
      name: "Emerald Executive",
      category: "modern_professional",
      description: "Deep forest emerald gradient header with crisp teal conversion accents.",
      primary: "#064E3B", accent: "#0D9488", secondary: "#10B981",
      layout: "classic", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "CLASSIC+", legacy: true,
      keywords: "emerald teal green executive professional original legacy"
    },
    {
      id: "minimal",
      name: "Minimal Slate Pro",
      category: "modern_professional",
      description: "Understated cool-slate executive card focused on pure clarity and speed.",
      primary: "#1E293B", accent: "#475569", secondary: "#94A3B8",
      layout: "classic", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "MINIMAL", legacy: true,
      keywords: "minimal slate clean neutral simple original legacy"
    },
    {
      id: "bento-noir",
      name: "Bento Noir",
      category: "modern_professional",
      description: "Apple-inspired pitch-dark modular bento grid with crisp hairline borders.",
      primary: "#09090B", accent: "#3B82F6", secondary: "#22D3EE",
      layout: "bento", effect: "none", font: "jakarta", surface: "dark",
      avatar: "squircle", btn: "rounded", pattern: "dots", badge: "BENTO", featured: true,
      keywords: "bento dark apple noir modern grid minimal"
    },
    {
      id: "bento-chalk",
      name: "Bento Chalk Light",
      category: "modern_professional",
      description: "Bright modular bento layout with airy whitespace and crisp slate tiles.",
      primary: "#0F172A", accent: "#2563EB", secondary: "#0D9488",
      layout: "bento", effect: "none", font: "jakarta", surface: "light",
      avatar: "squircle", btn: "rounded", pattern: "none", badge: "BENTO LIGHT",
      keywords: "bento white light clean grid modern corporate"
    },
    {
      id: "swiss-stripe",
      name: "Swiss Grid Spine",
      category: "modern_professional",
      description: "Bold vertical color spine with sharp Helvetica-style typographic alignment.",
      primary: "#0F172A", accent: "#DC2626", secondary: "#475569",
      layout: "sidebar_stripe", effect: "none", font: "grotesk", surface: "light",
      avatar: "sharp", btn: "sharp", pattern: "grid", badge: "SWISS",
      keywords: "swiss grid spine sidebar red minimal typography"
    },
    {
      id: "obsidian-exec",
      name: "Obsidian Executive",
      category: "modern_professional",
      description: "C-suite dark charcoal identity with restrained silver lines and spotlight top.",
      primary: "#0B0F14", accent: "#CBD5E1", secondary: "#38BDF8",
      layout: "spotlight_hero", effect: "shimmer_wave", font: "serif_lux", surface: "dark",
      avatar: "circle", btn: "outline", pattern: "none", badge: "EXEC", featured: true,
      keywords: "executive ceo founder dark luxury obsidian corporate"
    },
    {
      id: "midnight-gradient",
      name: "Midnight Cobalt",
      category: "modern_professional",
      description: "Deep indigo-to-cobalt executive gradient with sleek horizontal card bar.",
      primary: "#0F172A", accent: "#3B82F6", secondary: "#6366F1",
      layout: "compact_horizontal", effect: "aurora_drift", font: "jakarta", surface: "dark",
      avatar: "rounded", btn: "pill", pattern: "dots", badge: "MIDNIGHT",
      keywords: "midnight navy blue gradient corporate sleek"
    },
    {
      id: "ivory-editorial",
      name: "Ivory Editorial",
      category: "modern_professional",
      description: "Magazine-inspired ivory canvas with dramatic serif display name & clean rules.",
      primary: "#1C1917", accent: "#78716C", secondary: "#A8A29E",
      layout: "editorial", effect: "none", font: "serif_lux", surface: "cream",
      avatar: "circle", btn: "outline", pattern: "none", badge: "EDITORIAL",
      keywords: "editorial serif ivory magazine luxury clean"
    },
    {
      id: "nordic-frost",
      name: "Nordic Frost",
      category: "modern_professional",
      description: "Scandinavian pale-blue glass aesthetic with calm geometry and pill buttons.",
      primary: "#1E3A5F", accent: "#0284C7", secondary: "#0D9488",
      layout: "floating_glass", effect: "none", font: "rounded", surface: "glass_light",
      avatar: "squircle", btn: "pill", pattern: "dots", badge: "NORDIC",
      keywords: "nordic scandinavian clean frost minimal light blue"
    },
    {
      id: "monolith-stack",
      name: "Monolith Stack",
      category: "modern_professional",
      description: "Architectural layered charcoal cards creating sharp shadow depth.",
      primary: "#18181B", accent: "#F59E0B", secondary: "#71717A",
      layout: "layered_stack", effect: "none", font: "grotesk", surface: "dark",
      avatar: "sharp", btn: "sharp", pattern: "diagonal", badge: "MONOLITH",
      keywords: "monolith dark amber geometric stacked modern"
    },
    {
      id: "platinum-crest",
      name: "Platinum Crest",
      category: "modern_professional",
      description: "Top angled ribbon crest over crisp brushed-platinum corporate stationery.",
      primary: "#1E293B", accent: "#64748B", secondary: "#334155",
      layout: "ribbon_banner", effect: "shimmer_wave", font: "classic", surface: "metal",
      avatar: "diamond", btn: "rounded", pattern: "diagonal", badge: "PLATINUM",
      keywords: "platinum silver ribbon crest corporate formal"
    },
    {
      id: "sapphire-split",
      name: "Sapphire Split",
      category: "modern_professional",
      description: "Crisp diagonal royal-blue divider contrasting deep sapphire against white.",
      primary: "#172554", accent: "#2563EB", secondary: "#0EA5E9",
      layout: "split_diagonal", effect: "none", font: "jakarta", surface: "light",
      avatar: "circle", btn: "pill", pattern: "none", badge: "SPLIT",
      keywords: "sapphire blue diagonal split business corporate"
    },
    {
      id: "graphite-folio",
      name: "Graphite Portfolio",
      category: "modern_professional",
      description: "Editorial dark graphite portfolio card designed for product leaders.",
      primary: "#111827", accent: "#14B8A6", secondary: "#38BDF8",
      layout: "editorial", effect: "none", font: "grotesk", surface: "dark",
      avatar: "squircle", btn: "outline", pattern: "dots", badge: "PORTFOLIO",
      keywords: "portfolio graphite dark designer pm product leader"
    },
    {
      id: "alabaster-arch",
      name: "Alabaster Arch",
      category: "modern_professional",
      description: "Warm alabaster minimal card with sculpted arch portrait header.",
      primary: "#292524", accent: "#0D9488", secondary: "#D6D3D1",
      layout: "arch_portrait", effect: "none", font: "editorial", surface: "cream",
      avatar: "arch", btn: "pill", pattern: "none", badge: "ARCH",
      keywords: "arch warm white clean alabaster minimal modern"
    },
    {
      id: "azure-horizon",
      name: "Azure Horizon",
      category: "modern_professional",
      description: "Fresh corporate sky-to-cobalt gradient card with sharp card-bar proportions.",
      primary: "#0369A1", accent: "#2563EB", secondary: "#06B6D4",
      layout: "compact_horizontal", effect: "none", font: "jakarta", surface: "gradient",
      avatar: "circle", btn: "glass", pattern: "waves", badge: "AZURE",
      keywords: "azure blue gradient corporate modern clean"
    },
    {
      id: "sage-minimal",
      name: "Sage & Charcoal",
      category: "modern_professional",
      description: "Calm botanical sage spine paired with structured dark charcoal typography.",
      primary: "#1C2B26", accent: "#059669", secondary: "#6EE7B7",
      layout: "sidebar_stripe", effect: "none", font: "rounded", surface: "cream",
      avatar: "squircle", btn: "rounded", pattern: "none", badge: "SAGE",
      keywords: "sage green calm minimal organic professional"
    },
    {
      id: "velvet-navy",
      name: "Velvet Navy Brass",
      category: "modern_professional",
      description: "Classic boardroom navy paired with understated warm brass hairline rules.",
      primary: "#0C1830", accent: "#CA8A04", secondary: "#FACC15",
      layout: "ribbon_banner", effect: "none", font: "serif_lux", surface: "dark",
      avatar: "circle", btn: "outline", pattern: "dots", badge: "BOARDROOM",
      keywords: "navy brass gold executive corporate boardroom"
    },
    {
      id: "carbon-geo",
      name: "Carbon Geometric",
      category: "modern_professional",
      description: "Modern angular hex pattern behind ultra-crisp monochrome action rows.",
      primary: "#171717", accent: "#404040", secondary: "#A3A3A3",
      layout: "split_diagonal", effect: "none", font: "grotesk", surface: "light",
      avatar: "hex", btn: "sharp", pattern: "hex_mesh", badge: "GEO",
      keywords: "geometric carbon monochrome hexagon sharp modern"
    },
    {
      id: "neumo-cloud",
      name: "Soft Cloud Neumo",
      category: "modern_professional",
      description: "Tactile neumorphic soft-shadow surfaces engineered for calm modern appeal.",
      primary: "#334155", accent: "#2563EB", secondary: "#0D9488",
      layout: "classic", effect: "none", font: "rounded", surface: "paper",
      avatar: "circle", btn: "soft_neumo", pattern: "none", badge: "NEUMO",
      keywords: "neumorphism soft shadow cloud tactile modern light"
    },
    {
      id: "violet-exec-bento",
      name: "Indigo SaaS Bento",
      category: "modern_professional",
      description: "High-converting startup founder bento grid in electric indigo and chalk.",
      primary: "#1E1B4B", accent: "#4F46E5", secondary: "#06B6D4",
      layout: "bento", effect: "tilt_3d", font: "jakarta", surface: "light",
      avatar: "squircle", btn: "rounded", pattern: "dots", badge: "STARTUP",
      keywords: "saas startup founder indigo bento modern tech"
    },
    {
      id: "slate-ledger-pro",
      name: "Modern Ledger",
      category: "modern_professional",
      description: "Clean dotted-line ledger layout that puts every contact link in sharp order.",
      primary: "#0F172A", accent: "#0D9488", secondary: "#2563EB",
      layout: "receipt_ledger", effect: "none", font: "mono", surface: "paper",
      avatar: "sharp", btn: "outline", pattern: "none", badge: "LEDGER",
      keywords: "ledger tabular clean contact structured modern"
    },

    # =========================================================================
    # C. CREATIVE & ARTISTIC THEMES (16)
    # =========================================================================
    {
      id: "cyberpunk-neon",
      name: "Cyberpunk Neon",
      category: "creative_artistic",
      description: "Electric magenta-cyan neon border glow over a sleek obsidian grid.",
      primary: "#090418", accent: "#EC4899", secondary: "#06B6D4",
      layout: "spotlight_hero", effect: "neon_pulse", font: "display", surface: "dark",
      avatar: "hex", btn: "glow", pattern: "grid", badge: "NEON", featured: true,
      keywords: "cyberpunk neon pink cyan glow futuristic dark"
    },
    {
      id: "sunset-boulevard",
      name: "Sunset Boulevard",
      category: "creative_artistic",
      description: "Vivid coral-to-amber-to-magenta animated gradient bathed in warm light.",
      primary: "#431407", accent: "#F97316", secondary: "#EC4899",
      layout: "split_diagonal", effect: "aurora_drift", font: "display", surface: "gradient",
      avatar: "circle", btn: "glass", pattern: "waves", badge: "GRADIENT",
      keywords: "sunset coral orange pink colorful gradient artistic"
    },
    {
      id: "brutalist-pop",
      name: "Neo-Brutalist Pop",
      category: "creative_artistic",
      description: "Punchy yellow-and-ink comic-sharp borders with bold offset drop shadows.",
      primary: "#000000", accent: "#FACC15", secondary: "#2563EB",
      layout: "sidebar_stripe", effect: "none", font: "display", surface: "cream",
      avatar: "sharp", btn: "shadow_brutal", pattern: "dots", badge: "BRUTALIST", featured: true,
      keywords: "neo brutalism pop yellow bold shadow creative comic"
    },
    {
      id: "acid-lime-rave",
      name: "Acid Lime Studio",
      category: "creative_artistic",
      description: "High-energy black and electric lime pairing built to stand out instantly.",
      primary: "#0A0A0A", accent: "#84CC16", secondary: "#A3E635",
      layout: "editorial", effect: "neon_pulse", font: "display", surface: "dark",
      avatar: "diamond", btn: "sharp", pattern: "diagonal", badge: "ACID",
      keywords: "acid lime neon green bold creative edgy studio"
    },
    {
      id: "prism-candy",
      name: "Candy Gradient Flow",
      category: "creative_artistic",
      description: "Playful pastel mesh orbs morphing gently behind a bright rounded layout.",
      primary: "#4A044E", accent: "#E879F9", secondary: "#38BDF8",
      layout: "floating_glass", effect: "morph_blob", font: "rounded", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "none", badge: "PASTEL",
      keywords: "pastel candy colorful gradient morph blob playful"
    },
    {
      id: "terracotta-studio",
      name: "Terracotta Clay",
      category: "creative_artistic",
      description: "Artisanal warm clay and cream editorial layout with organic paper grain.",
      primary: "#7C2D12", accent: "#C2410C", secondary: "#EA580C",
      layout: "arch_portrait", effect: "none", font: "editorial", surface: "cream",
      avatar: "arch", btn: "rounded", pattern: "noise", badge: "ARTISAN",
      keywords: "terracotta clay warm earthy artisan craft ceramic"
    },
    {
      id: "tokyo-arcade",
      name: "Tokyo Retro Pass",
      category: "creative_artistic",
      description: "Ticket-stub retro pass with vibrant crimson stripes and crisp pixel feel.",
      primary: "#18181B", accent: "#F43F5E", secondary: "#FBBF24",
      layout: "ticket_stub", effect: "scanline_glow", font: "mono", surface: "dark",
      avatar: "sharp", btn: "shadow_brutal", pattern: "stripes", badge: "ARCADE",
      keywords: "tokyo arcade retro pass ticket red neon game"
    },
    {
      id: "cobalt-bauhaus",
      name: "Bauhaus Primary",
      category: "creative_artistic",
      description: "Modernist geometric tribute balancing cobalt, vermilion, and clean white.",
      primary: "#1D4ED8", accent: "#EF4444", secondary: "#FACC15",
      layout: "split_diagonal", effect: "cube_float", font: "grotesk", surface: "light",
      avatar: "circle", btn: "shadow_brutal", pattern: "grid", badge: "BAUHAUS",
      keywords: "bauhaus geometric primary art poster colorful"
    },
    {
      id: "velvet-iris",
      name: "Velvet Iris Abstract",
      category: "creative_artistic",
      description: "Rich ultraviolet abstract orbs shimmering softly behind frosted action tiles.",
      primary: "#2E1065", accent: "#A855F7", secondary: "#F472B6",
      layout: "bento", effect: "floating_orbs", font: "display", surface: "glass_dark",
      avatar: "squircle", btn: "glass", pattern: "noise", badge: "ABSTRACT",
      keywords: "purple violet iris abstract glowing gradient creative"
    },
    {
      id: "cosmic-coral",
      name: "Cosmic Coral Drift",
      category: "creative_artistic",
      description: "Floating stardust particles paired with coral-peach cosmic gradients.",
      primary: "#1E1B4B", accent: "#FB7185", secondary: "#FDBA74",
      layout: "polaroid", effect: "particles", font: "serif_lux", surface: "dark",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "COSMIC",
      keywords: "cosmic coral stars peach space creative art"
    },
    {
      id: "y2k-chrome",
      name: "Y2K Liquid Chrome",
      category: "creative_artistic",
      description: "Retro-futuristic metallic sheen with iridescent holo highlights and bold type.",
      primary: "#18181B", accent: "#60A5FA", secondary: "#E879F9",
      layout: "ribbon_banner", effect: "holo_foil", font: "display", surface: "metal",
      avatar: "hex", btn: "pill", pattern: "diagonal", badge: "Y2K",
      keywords: "y2k chrome holographic futuristic retro silver"
    },
    {
      id: "monet-mist",
      name: "Watercolor Mist",
      category: "creative_artistic",
      description: "Soft painter's palette of lavender, mint, and sky drifting in slow harmony.",
      primary: "#1E293B", accent: "#6366F1", secondary: "#2DD4BF",
      layout: "arch_portrait", effect: "aurora_drift", font: "editorial", surface: "glass_light",
      avatar: "circle", btn: "soft_neumo", pattern: "waves", badge: "PASTEL",
      keywords: "watercolor soft mist artist painter gentle lavender"
    },
    {
      id: "ink-manifesto",
      name: "Ink & Vermilion",
      category: "creative_artistic",
      description: "High-contrast poster typography with dramatic ink-black rules & red accent.",
      primary: "#09090B", accent: "#E11D48", secondary: "#F8FAFC",
      layout: "editorial", effect: "none", font: "display", surface: "paper",
      avatar: "sharp", btn: "sharp", pattern: "stripes", badge: "POSTER",
      keywords: "poster ink black red typography manifesto editorial"
    },
    {
      id: "prism-stack-pop",
      name: "Confetti Stack",
      category: "creative_artistic",
      description: "Joyful layered color blocks with energetic angled offset depth.",
      primary: "#0F172A", accent: "#EC4899", secondary: "#F59E0B",
      layout: "layered_stack", effect: "morph_blob", font: "rounded", surface: "light",
      avatar: "squircle", btn: "shadow_brutal", pattern: "dots", badge: "PLAYFUL",
      keywords: "colorful stacked playful joyful creative studio"
    },
    {
      id: "electric-indigo-wave",
      name: "Electric Soundwave",
      category: "creative_artistic",
      description: "Dynamic pulsing aura and rhythmic wave geometry for music & audio creators.",
      primary: "#0B1026", accent: "#38BDF8", secondary: "#818CF8",
      layout: "spotlight_hero", effect: "ripple_hover", font: "grotesk", surface: "dark",
      avatar: "circle", btn: "glow", pattern: "waves", badge: "AUDIO",
      keywords: "music audio soundwave dj pulse electric creative"
    },
    {
      id: "magma-ember",
      name: "Magma Ember",
      category: "creative_artistic",
      description: "Volcanic obsidian surface glowing from within with molten amber sparks.",
      primary: "#140704", accent: "#EF4444", secondary: "#F59E0B",
      layout: "compact_horizontal", effect: "particles", font: "display", surface: "dark",
      avatar: "diamond", btn: "glow", pattern: "noise", badge: "EMBER",
      keywords: "fire ember lava magma orange red dark dramatic"
    },

    # =========================================================================
    # D. INDUSTRY & PROFESSION-BASED THEMES (33 — 7 bespoke 3D showcases + 26)
    # =========================================================================
    {
      id: "aero-renewables",
      name: "Aero Renewables 3D",
      category: "industry_profession",
      description: "Signature 3D aero glass card with spinning wind turbine, rolling hills backdrop, drifting leaves & tactile push buttons.",
      primary: "#0F1F18", accent: "#2D9E5F", secondary: "#0D9488",
      layout: "showcase_aero", effect: "tilt_3d", font: "jakarta", surface: "glass_light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "CLEAN ENERGY", featured: true,
      keywords: "renewable energy wind turbine solar green clean tech sustainability aero glass 3d engineer climate"
    },
    {
      id: "medcare-pulse",
      name: "MedCare Clinical 3D",
      category: "industry_profession",
      description: "Purpose-built healthcare card with live ECG heartbeat trace, floating medical crest, crisp clinical sheet & patient-ready actions.",
      primary: "#0C2340", accent: "#0D9488", secondary: "#0369A1",
      layout: "showcase_medical", effect: "tilt_3d", font: "rounded", surface: "light",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "HEALTHCARE", featured: true,
      keywords: "doctor physician surgeon dentist nurse clinic hospital medical healthcare patient care cardiologist pediatrician"
    },
    {
      id: "chalkboard-educator",
      name: "Scholarly Chalkboard",
      category: "industry_profession",
      description: "Warm notebook & chalkboard desk card with animated open book, bookmark ribbon, ruled index cards & friendly educator feel.",
      primary: "#1E3A34", accent: "#D97706", secondary: "#0F766E",
      layout: "showcase_teacher", effect: "tilt_3d", font: "classic", surface: "cream",
      avatar: "rounded", btn: "rounded", pattern: "dots", badge: "EDUCATOR", featured: true,
      keywords: "teacher tutor school educator classroom instructor coach mentor education learning books"
    },
    {
      id: "oxford-professor",
      name: "Oxford Monograph",
      category: "industry_profession",
      description: "Distinguished academic monograph with antique ivory stock, gilt double border, laurel crest & animated research orbit.",
      primary: "#4A1525", accent: "#B08D57", secondary: "#7C2D12",
      layout: "showcase_professor", effect: "tilt_3d", font: "editorial", surface: "cream",
      avatar: "circle", btn: "outline", pattern: "none", badge: "ACADEMIC", featured: true,
      keywords: "professor researcher phd lecturer dean scientist university college academic journal monograph scholar"
    },
    {
      id: "apex-closer",
      name: "Apex Closer Dynamic",
      category: "industry_profession",
      description: "High-energy sales & growth card with diagonal momentum slash, rising chart bars, soaring arrow & conversion-first CTAs.",
      primary: "#0F172A", accent: "#F97316", secondary: "#2563EB",
      layout: "showcase_sales", effect: "tilt_3d", font: "display", surface: "dark",
      avatar: "squircle", btn: "rounded", pattern: "diagonal", badge: "SALES PRO", featured: true,
      keywords: "sales salesperson salesman business development bde account executive closer networking growth revenue realtor"
    },
    {
      id: "boardroom-exec",
      name: "Boardroom Executive",
      category: "industry_profession",
      description: "Authoritative C-suite obsidian dossier with brushed-gold vertical spine, animated geometric prism & minimal leadership polish.",
      primary: "#0B1120", accent: "#C9A96E", secondary: "#64748B",
      layout: "showcase_manager", effect: "tilt_3d", font: "serif_lux", surface: "dark",
      avatar: "sharp", btn: "outline", pattern: "none", badge: "EXECUTIVE", featured: true,
      keywords: "manager director vp ceo executive leadership operations project product management corporate boss"
    },
    {
      id: "nexus-engineer",
      name: "Nexus Engineer Blueprint",
      category: "industry_profession",
      description: "Adaptive CAD blueprint card that auto-tailors artwork & palette to Software, Mechanical, Civil, Electrical, Electronics, Chemical, Automotive & Aerospace.",
      primary: "#0F172A", accent: "#38BDF8", secondary: "#F59E0B",
      layout: "showcase_engineer", effect: "tilt_3d", font: "grotesk", surface: "dark",
      avatar: "hex", btn: "sharp", pattern: "blueprint", badge: "ENGINEER", featured: true,
      keywords: "engineer engineering software it mechanical civil electrical electronics embedded vlsi chemical automotive aerospace structural cad blueprint devops"
    },
    {
      id: "sports-broadcast",
      name: "Sports Broadcast Lime",
      category: "industry_profession",
      description: "High-energy obsidian & electric neon-lime broadcast card with pulsing live pill, split stat grid, tabbed highlights, floating 5-slot dock & adaptive sport emblems.",
      primary: "#0E1012", accent: "#C6FF00", secondary: "#8BA330",
      layout: "showcase_sports", effect: "none", font: "display", surface: "dark",
      avatar: "circle", btn: "pill", pattern: "none", badge: "SPORTS PRO", featured: true,
      keywords: "sports athlete coach cricket football basketball tennis badminton fitness gym trainer instructor academy sports manager physiotherapist event organizer broadcast"
    },
    {
      id: "royal-king-neon",
      name: "Royal King Neon",
      category: "industry_profession",
      description: "Luxury uranium & emerald neon card with blood-red inner border, rotating conic energy beam, particle burst & cinematic 3D Royal King playing-card reveal.",
      primary: "#07150D", accent: "#39FF14", secondary: "#8B1E32",
      layout: "showcase_royal_king", effect: "none", font: "jakarta", surface: "dark",
      avatar: "circle", btn: "rounded", pattern: "grid", badge: "ROYAL NEON", featured: true,
      keywords: "royal king neon uranium emerald luxury vip executive founder premium playing card 3d flip reveal cinematic blood red crown"
    },
    {
      id: "dev-terminal",
      name: "Dev Terminal IDE",
      category: "industry_profession",
      description: "Code-editor window bar, monospace typography, and subtle scanline glow.",
      primary: "#0D1117", accent: "#38BDF8", secondary: "#22C55E",
      layout: "terminal", effect: "scanline_glow", font: "mono", surface: "dark",
      avatar: "rounded", btn: "sharp", pattern: "grid", badge: "DEV / IT", featured: true,
      keywords: "software developer programmer engineer code terminal it tech"
    },
    {
      id: "cloud-architect",
      name: "Cloud Systems Grid",
      category: "industry_profession",
      description: "Circuit-patterned tech bento card built for DevOps, AI, and IT engineers.",
      primary: "#0B132B", accent: "#06B6D4", secondary: "#6366F1",
      layout: "bento", effect: "tilt_3d", font: "mono", surface: "dark",
      avatar: "hex", btn: "glass", pattern: "circuit", badge: "TECH / AI",
      keywords: "cloud devops ai data engineer software architect tech"
    },
    {
      id: "medical-care",
      name: "Clinical Care Teal",
      category: "industry_profession",
      description: "Reassuring sterile white & calming teal design tailored for clinics & doctors.",
      primary: "#0F4C5C", accent: "#0D9488", secondary: "#38BDF8",
      layout: "compact_horizontal", effect: "none", font: "rounded", surface: "light",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "HEALTH", featured: true,
      keywords: "doctor hospital clinic medical healthcare dentist nurse"
    },
    {
      id: "wellness-pulse",
      name: "Pulse Diagnostics",
      category: "industry_profession",
      description: "Clean modern healthcare card with gentle calming ripple accent around avatar.",
      primary: "#064E3B", accent: "#10B981", secondary: "#0EA5E9",
      layout: "spotlight_hero", effect: "ripple_hover", font: "rounded", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "waves", badge: "CLINIC",
      keywords: "therapy pharmacy wellness healthcare doctor physio"
    },
    {
      id: "legal-chambers",
      name: "Legal Chambers",
      category: "industry_profession",
      description: "Authoritative deep mahogany-navy & antique gold serif stationery for advocates.",
      primary: "#0F172A", accent: "#B45309", secondary: "#D4AF37",
      layout: "editorial", effect: "none", font: "serif_lux", surface: "cream",
      avatar: "sharp", btn: "outline", pattern: "stripes", badge: "LEGAL", featured: true,
      keywords: "lawyer advocate attorney legal law court consultant"
    },
    {
      id: "architect-blueprint",
      name: "CAD Blueprint",
      category: "industry_profession",
      description: "Technical blueprint drafting grid with sharp geometric lines & crisp type.",
      primary: "#0C2D57", accent: "#38BDF8", secondary: "#E0F2FE",
      layout: "sidebar_stripe", effect: "none", font: "mono", surface: "dark",
      avatar: "sharp", btn: "sharp", pattern: "blueprint", badge: "ARCH",
      keywords: "architect interior designer civil engineer cad blueprint"
    },
    {
      id: "interior-atelier",
      name: "Interior Atelier",
      category: "industry_profession",
      description: "Tactile linen-cream arch frame celebrating warm spatial design & craftsmanship.",
      primary: "#292524", accent: "#A16207", secondary: "#D6D3D1",
      layout: "arch_portrait", effect: "none", font: "editorial", surface: "cream",
      avatar: "arch", btn: "outline", pattern: "noise", badge: "INTERIOR",
      keywords: "interior designer decor furniture studio architecture"
    },
    {
      id: "real-estate-luxe",
      name: "Estates & Skyline",
      category: "industry_profession",
      description: "Premium midnight-and-gold property broker card with angled luxury ribbon.",
      primary: "#111827", accent: "#D4AF37", secondary: "#0D9488",
      layout: "ribbon_banner", effect: "shimmer_wave", font: "serif_lux", surface: "dark",
      avatar: "rounded", btn: "rounded", pattern: "diagonal", badge: "REALTY",
      keywords: "real estate agent broker property realtor housing"
    },
    {
      id: "photo-darkroom",
      name: "Aperture Darkroom",
      category: "industry_profession",
      description: "Gallery polaroid frame floating over matte black darkroom mood lighting.",
      primary: "#09090B", accent: "#F59E0B", secondary: "#E4E4E7",
      layout: "polaroid", effect: "tilt_3d", font: "grotesk", surface: "dark",
      avatar: "sharp", btn: "outline", pattern: "noise", badge: "PHOTO",
      keywords: "photographer filmmaker videographer camera studio wedding"
    },
    {
      id: "graphic-studio",
      name: "Swatch Design Lab",
      category: "industry_profession",
      description: "Vibrant studio deck with layered swatches and expressive geometric fonts.",
      primary: "#18181B", accent: "#EC4899", secondary: "#2563EB",
      layout: "layered_stack", effect: "morph_blob", font: "display", surface: "light",
      avatar: "squircle", btn: "shadow_brutal", pattern: "dots", badge: "DESIGN",
      keywords: "graphic designer ui ux illustrator creative agency"
    },
    {
      id: "digital-marketer",
      name: "Growth Metrics",
      category: "industry_profession",
      description: "High-contrast analytics bento card engineered for marketers & growth leads.",
      primary: "#0F172A", accent: "#10B981", secondary: "#2563EB",
      layout: "bento", effect: "none", font: "jakarta", surface: "light",
      avatar: "circle", btn: "pill", pattern: "grid", badge: "MARKETING",
      keywords: "digital marketing seo social media growth ads agency"
    },
    {
      id: "bistro-menu",
      name: "Artisan Bistro",
      category: "industry_profession",
      description: "Warm chalk-and-espresso dotted ledger card inspired by fine cafe menus.",
      primary: "#3E2723", accent: "#D97706", secondary: "#F59E0B",
      layout: "receipt_ledger", effect: "none", font: "editorial", surface: "cream",
      avatar: "circle", btn: "rounded", pattern: "noise", badge: "CAFE / FOOD", featured: true,
      keywords: "restaurant cafe bakery chef food coffee bistro catering"
    },
    {
      id: "retail-boutique",
      name: "Boutique Tag Pass",
      category: "industry_profession",
      description: "Stylish perforated hang-tag card crafted for retail shops & e-commerce.",
      primary: "#1E293B", accent: "#E11D48", secondary: "#FB7185",
      layout: "ticket_stub", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "pill", pattern: "stripes", badge: "RETAIL",
      keywords: "retail shop store ecommerce fashion clothing boutique"
    },
    {
      id: "salon-glamour",
      name: "Velvet Salon & Spa",
      category: "industry_profession",
      description: "Soft blush arch frame with delicate champagne sheen for beauty specialists.",
      primary: "#4C0519", accent: "#EC4899", secondary: "#F59E0B",
      layout: "arch_portrait", effect: "shimmer_wave", font: "serif_lux", surface: "cream",
      avatar: "arch", btn: "pill", pattern: "none", badge: "BEAUTY",
      keywords: "beauty salon spa makeup artist hair stylist skincare"
    },
    {
      id: "fitness-forge",
      name: "Iron & Volt Fitness",
      category: "industry_profession",
      description: "Aggressive diagonal split with high-energy ember orange for coaches & gyms.",
      primary: "#0A0A0A", accent: "#F97316", secondary: "#EF4444",
      layout: "split_diagonal", effect: "tilt_3d", font: "display", surface: "dark",
      avatar: "hex", btn: "sharp", pattern: "diagonal", badge: "FITNESS",
      keywords: "fitness gym trainer coach yoga sports athlete crossfit"
    },
    {
      id: "educator-campus",
      name: "Academic Slate",
      category: "industry_profession",
      description: "Trustworthy campus navy and emerald ribbon card for teachers & tutors.",
      primary: "#1E3A8A", accent: "#0D9488", secondary: "#F59E0B",
      layout: "ribbon_banner", effect: "none", font: "classic", surface: "paper",
      avatar: "circle", btn: "rounded", pattern: "dots", badge: "EDUCATION",
      keywords: "teacher professor tutor school coaching education academy"
    },
    {
      id: "finance-vault",
      name: "Capital Advisory",
      category: "industry_profession",
      description: "Structured forest-green ledger layout conveying trust, wealth & precision.",
      primary: "#052E16", accent: "#16A34A", secondary: "#CA8A04",
      layout: "receipt_ledger", effect: "shimmer_wave", font: "serif_lux", surface: "light",
      avatar: "sharp", btn: "outline", pattern: "grid", badge: "FINANCE",
      keywords: "finance ca accountant tax advisor wealth banking insurance"
    },
    {
      id: "travel-voyage",
      name: "Voyage Boarding Pass",
      category: "industry_profession",
      description: "Authentic airline boarding-pass silhouette built for travel & tour agents.",
      primary: "#0C4A6E", accent: "#F97316", secondary: "#0EA5E9",
      layout: "ticket_stub", effect: "none", font: "grotesk", surface: "paper",
      avatar: "rounded", btn: "pill", pattern: "waves", badge: "TRAVEL",
      keywords: "travel agency tour holiday visa flight hotel guide"
    },
    {
      id: "construction-build",
      name: "Steel & Safety",
      category: "industry_profession",
      description: "Industrial hazard-amber & steel-slate blueprint design for builders.",
      primary: "#1E293B", accent: "#F59E0B", secondary: "#FACC15",
      layout: "sidebar_stripe", effect: "none", font: "grotesk", surface: "dark",
      avatar: "sharp", btn: "sharp", pattern: "stripes", badge: "BUILD",
      keywords: "construction builder contractor civil hardware plumbing electrical"
    },
    {
      id: "auto-motors",
      name: "Turbo Carbon",
      category: "industry_profession",
      description: "Motorsport red-and-carbon metallic deck with diagonal light sweep.",
      primary: "#0F0F11", accent: "#DC2626", secondary: "#94A3B8",
      layout: "split_diagonal", effect: "shimmer_wave", font: "display", surface: "metal",
      avatar: "diamond", btn: "sharp", pattern: "diagonal", badge: "AUTO",
      keywords: "automobile car showroom mechanic detailing bike dealer"
    },
    {
      id: "freelance-creator",
      name: "Indie Creator Hub",
      category: "industry_profession",
      description: "Approachable floating glass bento hub built for solo freelancers & makers.",
      primary: "#1E1B4B", accent: "#6366F1", secondary: "#14B8A6",
      layout: "bento", effect: "floating_orbs", font: "rounded", surface: "glass_light",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "FREELANCE",
      keywords: "freelancer consultant creator writer developer solo indie"
    },
    {
      id: "biz-consultant",
      name: "Strategy Brief",
      category: "industry_profession",
      description: "Sharp executive strategy sheet balancing deep navy, slate, and crisp rules.",
      primary: "#0F172A", accent: "#2563EB", secondary: "#475569",
      layout: "compact_horizontal", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "grid", badge: "STRATEGY",
      keywords: "business consultant management advisor strategy corporate"
    },
    {
      id: "event-planner",
      name: "Gala Invitation Pass",
      category: "industry_profession",
      description: "Celebratory midnight-and-gold shimmer ticket crafted for event planners.",
      primary: "#1E1038", accent: "#F59E0B", secondary: "#EC4899",
      layout: "ticket_stub", effect: "particles", font: "serif_lux", surface: "dark",
      avatar: "arch", btn: "pill", pattern: "dots", badge: "EVENTS",
      keywords: "event planner wedding party decorator coordinator gala"
    },
    {
      id: "jewellery-atelier",
      name: "Crown Fine Jewel",
      category: "industry_profession",
      description: "Opulent obsidian & rose-gold foil card tailored for boutiques & jewelers.",
      primary: "#140F16", accent: "#E11D48", secondary: "#FDE68A",
      layout: "arch_portrait", effect: "holo_foil", font: "editorial", surface: "dark",
      avatar: "diamond", btn: "outline", pattern: "diagonal", badge: "JEWELRY",
      keywords: "jewelry jewellery gold diamond watch luxury boutique"
    },
    {
      id: "agri-organic",
      name: "Harvest Organic",
      category: "industry_profession",
      description: "Fresh leaf-green & parchment card tailored for farms, florists & organic stores.",
      primary: "#14532D", accent: "#16A34A", secondary: "#84CC16",
      layout: "polaroid", effect: "none", font: "editorial", surface: "cream",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "ORGANIC",
      keywords: "organic farm agriculture florist garden nursery grocery"
    },
    {
      id: "logistics-express",
      name: "Express Route",
      category: "industry_profession",
      description: "Crisp high-contrast route-stripe card for couriers, transport & logistics.",
      primary: "#0F172A", accent: "#0EA5E9", secondary: "#F97316",
      layout: "compact_horizontal", effect: "none", font: "grotesk", surface: "paper",
      avatar: "sharp", btn: "rounded", pattern: "stripes", badge: "LOGISTICS",
      keywords: "logistics transport courier delivery fleet shipping cargo"
    },

    # =========================================================================
    # E. SIMPLE & TRADITIONAL THEMES (16 — includes original legacy "slate")
    # =========================================================================
    {
      id: "slate",
      name: "DigitalSlate Classic",
      category: "simple_traditional",
      description: "The original DigitalSlate visiting card — clean, fast, and universally loved.",
      primary: "#0F172A", accent: "#2563EB", secondary: "#0D9488",
      layout: "classic", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "ORIGINAL", legacy: true, featured: true,
      keywords: "original default classic slate blue digital slate simple existing"
    },
    {
      id: "classic-ivory",
      name: "Ivory Stationery",
      category: "simple_traditional",
      description: "Warm cream cotton-paper aesthetic with timeless serif typography.",
      primary: "#1C1917", accent: "#57534E", secondary: "#A8A29E",
      layout: "compact_horizontal", effect: "none", font: "classic", surface: "cream",
      avatar: "rounded", btn: "outline", pattern: "none", badge: "CLASSIC",
      keywords: "ivory cream paper traditional cotton stationery serif"
    },
    {
      id: "pure-white-clean",
      name: "Pure White Contact",
      category: "simple_traditional",
      description: "Ultra-clean zero-clutter contact sheet built for effortless readability.",
      primary: "#111827", accent: "#2563EB", secondary: "#64748B",
      layout: "classic", effect: "none", font: "jakarta", surface: "light",
      avatar: "circle", btn: "outline", pattern: "none", badge: "PURE",
      keywords: "white pure clean simple contact readable minimal"
    },
    {
      id: "two-sided-classic",
      name: "Classic Two-Sided",
      category: "simple_traditional",
      description: "Traditional printed business card feel — tap to flip between front & contacts.",
      primary: "#1E293B", accent: "#0D9488", secondary: "#334155",
      layout: "flip_3d", effect: "none", font: "classic", surface: "paper",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "2-SIDED",
      keywords: "two sided flip traditional classic print card"
    },
    {
      id: "mariner-corporate",
      name: "Heritage Navy",
      category: "simple_traditional",
      description: "Formal navy corporate header paired with structured left-aligned contact buttons.",
      primary: "#172554", accent: "#1D4ED8", secondary: "#64748B",
      layout: "sidebar_stripe", effect: "none", font: "classic", surface: "light",
      avatar: "sharp", btn: "rounded", pattern: "none", badge: "HERITAGE",
      keywords: "navy corporate formal traditional office heritage"
    },
    {
      id: "burgundy-letter",
      name: "Burgundy Letterpress",
      category: "simple_traditional",
      description: "Distinguished deep burgundy accent bar over warm archival paper stock.",
      primary: "#450A0A", accent: "#991B1B", secondary: "#B45309",
      layout: "ribbon_banner", effect: "none", font: "serif_lux", surface: "cream",
      avatar: "circle", btn: "outline", pattern: "none", badge: "LETTERPRESS",
      keywords: "burgundy maroon letterpress formal traditional serif"
    },
    {
      id: "charcoal-standard",
      name: "Charcoal Standard",
      category: "simple_traditional",
      description: "Crisp dark charcoal top card bar with practical full-width contact rows.",
      primary: "#27272A", accent: "#52525B", secondary: "#0D9488",
      layout: "compact_horizontal", effect: "none", font: "jakarta", surface: "light",
      avatar: "sharp", btn: "rounded", pattern: "none", badge: "STANDARD",
      keywords: "charcoal gray simple standard office business"
    },
    {
      id: "teal-ledger",
      name: "Teal Directory",
      category: "simple_traditional",
      description: "Clean ledger-style contact directory with crisp separators and teal accents.",
      primary: "#134E4A", accent: "#0D9488", secondary: "#2563EB",
      layout: "receipt_ledger", effect: "none", font: "jakarta", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "DIRECTORY",
      keywords: "teal directory ledger contact list simple clean"
    },
    {
      id: "linen-minimal",
      name: "Soft Linen",
      category: "simple_traditional",
      description: "Warm sandy linen card crafted for calm, approachable local businesses.",
      primary: "#44403C", accent: "#0F766E", secondary: "#D6D3D1",
      layout: "classic", effect: "none", font: "rounded", surface: "cream",
      avatar: "circle", btn: "pill", pattern: "none", badge: "SOFT",
      keywords: "linen warm soft beige calm simple local shop"
    },
    {
      id: "mono-typographic",
      name: "Clean Typewriter",
      category: "simple_traditional",
      description: "Simple black-and-white editorial card where your name does all the talking.",
      primary: "#000000", accent: "#333333", secondary: "#737373",
      layout: "editorial", effect: "none", font: "mono", surface: "paper",
      avatar: "sharp", btn: "outline", pattern: "none", badge: "MONO",
      keywords: "black white monochrome typewriter clean simple"
    },
    {
      id: "cobalt-ribbon",
      name: "Royal Cobalt Ribbon",
      category: "simple_traditional",
      description: "Traditional royal-blue angled crest framing an easy-to-scan contact stack.",
      primary: "#1E40AF", accent: "#2563EB", secondary: "#38BDF8",
      layout: "ribbon_banner", effect: "none", font: "jakarta", surface: "light",
      avatar: "circle", btn: "rounded", pattern: "none", badge: "RIBBON",
      keywords: "royal blue cobalt ribbon clean traditional"
    },
    {
      id: "forest-standard",
      name: "Forest Ledger",
      category: "simple_traditional",
      description: "Grounded deep-green traditional business card for reliable local services.",
      primary: "#14532D", accent: "#15803D", secondary: "#0D9488",
      layout: "sidebar_stripe", effect: "none", font: "classic", surface: "paper",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "CLASSIC",
      keywords: "forest green traditional local shop reliable simple"
    },
    {
      id: "sky-friendly",
      name: "Sky Clean Card",
      category: "simple_traditional",
      description: "Light sky-blue approachable card with pill actions ideal for everyday use.",
      primary: "#0C4A6E", accent: "#0284C7", secondary: "#0D9488",
      layout: "classic", effect: "none", font: "rounded", surface: "light",
      avatar: "circle", btn: "pill", pattern: "dots", badge: "FRIENDLY",
      keywords: "sky light blue friendly simple clean everyday"
    },
    {
      id: "amber-corner",
      name: "Warm Corner Card",
      category: "simple_traditional",
      description: "Traditional diagonal split corner with warm amber tone on crisp white.",
      primary: "#78350F", accent: "#D97706", secondary: "#F59E0B",
      layout: "split_diagonal", effect: "none", font: "classic", surface: "light",
      avatar: "rounded", btn: "rounded", pattern: "none", badge: "WARM",
      keywords: "amber warm corner simple diagonal classic shop"
    },
    {
      id: "pewter-horizontal",
      name: "Pewter Card Print",
      category: "simple_traditional",
      description: "Sized and styled like a crisp wallet visiting card with instant action grid.",
      primary: "#334155", accent: "#0F172A", secondary: "#64748B",
      layout: "compact_horizontal", effect: "none", font: "jakarta", surface: "paper",
      avatar: "sharp", btn: "outline", pattern: "none", badge: "PRINT",
      keywords: "print wallet horizontal pewter gray simple classic"
    },
    {
      id: "ink-double-line",
      name: "Classic Double Border",
      category: "simple_traditional",
      description: "Timeless stationery framed with balanced proportions and clear CTA hierarchy.",
      primary: "#0F172A", accent: "#334155", secondary: "#0D9488",
      layout: "receipt_ledger", effect: "none", font: "serif_lux", surface: "cream",
      avatar: "circle", btn: "outline", pattern: "none", badge: "TIMELESS",
      keywords: "border stationery timeless formal simple classic"
    }
  ].freeze

  ALL = RAW_THEMES.map do |entry|
    DEFAULTS.merge(entry).freeze
  end.freeze

  BY_ID = ALL.index_by { |theme| theme[:id] }.freeze
  IDS = BY_ID.keys.freeze

  class << self
    def all
      ALL
    end

    def count
      ALL.size
    end

    def categories
      CATEGORIES
    end

    def category_counts
      counts = Hash.new(0)
      counts["all"] = ALL.size
      ALL.each { |t| counts[t[:category]] += 1 }
      counts
    end

    def find(id)
      BY_ID[id.to_s] || BY_ID["slate"]
    end

    def valid?(id)
      BY_ID.key?(id.to_s)
    end

    def showcase?(theme_or_id)
      theme = theme_or_id.is_a?(Hash) ? theme_or_id : find(theme_or_id)
      SHOWCASE_LAYOUTS.include?(theme[:layout])
    end

    def engineering_stream_config(stream_key)
      key = stream_key.to_s.strip.downcase
      ENGINEERING_STREAMS[key] || ENGINEERING_STREAMS["general"]
    end

    # Detects engineering specialization strictly from existing VisitingCard fields.
    def detect_engineering_stream(card)
      return "general" unless card

      haystack = [
        card.try(:professional_title),
        card.try(:designation),
        card.try(:business_category),
        card.try(:tagline),
        card.try(:bio),
        Array(card.try(:services_list)).join(" ")
      ].compact.join(" ").downcase

      return "general" if haystack.blank?

      ENGINEERING_STREAMS.each do |stream_key, cfg|
        next if stream_key == "general"

        return stream_key if cfg[:keywords].any? { |kw| haystack.match?(/\b#{Regexp.escape(kw)}\b/) }
      end

      "general"
    end

    def engineering_streams_payload
      ENGINEERING_STREAMS.map do |key, cfg|
        {
          key: key,
          label: cfg[:label],
          code: cfg[:code],
          primary: cfg[:primary],
          accent: cfg[:accent],
          secondary: cfg[:secondary],
          keywords: cfg[:keywords]
        }
      end
    end

    def sports_discipline_config(discipline_key)
      key = discipline_key.to_s.strip.downcase
      SPORTS_DISCIPLINES[key] || SPORTS_DISCIPLINES["general"]
    end

    # Detects sports discipline strictly from existing VisitingCard text fields.
    def detect_sports_discipline(card)
      return "general" unless card

      haystack = [
        card.try(:professional_title),
        card.try(:designation),
        card.try(:business_category),
        card.try(:tagline),
        card.try(:bio),
        Array(card.try(:services_list)).join(" ")
      ].compact.join(" ").downcase

      return "general" if haystack.blank?

      SPORTS_DISCIPLINES.each do |disc_key, cfg|
        next if disc_key == "general"

        return disc_key if cfg[:keywords].any? { |kw| haystack.match?(/\b#{Regexp.escape(kw)}\b/) }
      end

      "general"
    end

    def sports_disciplines_payload
      SPORTS_DISCIPLINES.map do |key, cfg|
        {
          key: key,
          label: cfg[:label],
          keywords: cfg[:keywords]
        }
      end
    end

    def by_category(category)
      return ALL if category.blank? || category.to_s == "all"

      ALL.select { |t| t[:category] == category.to_s }
    end

    def featured
      ALL.select { |t| t[:featured] }
    end

    def category_label(category_key)
      CATEGORIES.dig(category_key.to_s, :label) || category_key.to_s.humanize
    end

    # Safe CSS class list for rendering a card preview/frame in the given theme.
    def css_classes(theme_or_id)
      theme = theme_or_id.is_a?(Hash) ? theme_or_id : find(theme_or_id)
      [
        "vc-theme",
        "vc-layout-#{theme[:layout]}",
        "vc-effect-#{theme[:effect]}",
        "vc-font-#{theme[:font]}",
        "vc-surface-#{theme[:surface]}",
        "vc-avatar-#{theme[:avatar]}",
        "vc-btn-#{theme[:btn]}",
        "vc-pattern-#{theme[:pattern]}",
        "vc-id-#{theme[:id]}"
      ].join(" ")
    end

    # JSON-safe metadata for the interactive picker & preview modal (no user input).
    def picker_payload
      ALL.map do |t|
        {
          id: t[:id],
          name: t[:name],
          category: t[:category],
          categoryLabel: category_label(t[:category]),
          description: t[:description],
          primary: t[:primary],
          accent: t[:accent],
          secondary: t[:secondary],
          layout: t[:layout],
          effect: t[:effect],
          font: t[:font],
          surface: t[:surface],
          avatar: t[:avatar],
          btn: t[:btn],
          pattern: t[:pattern],
          badge: t[:badge],
          legacy: t[:legacy],
          showcase: SHOWCASE_LAYOUTS.include?(t[:layout]),
          cssClasses: css_classes(t)
        }
      end
    end
  end
end
