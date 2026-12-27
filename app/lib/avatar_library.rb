# frozen_string_literal: true

# Registry of 100 original, locally stored 2D & 3D SVG avatars under /public/avatars/.
# Zero external runtime URLs, zero licensing restrictions (100% original DigitalSlate assets).
module AvatarLibrary
  CATEGORIES = {
    "all" => "All Avatars",
    "2d" => "2D Illustrated",
    "3d" => "3D Sculpted",
    "business" => "Business",
    "creative" => "Creative",
    "tech" => "Tech & IT",
    "healthcare" => "Healthcare",
    "minimal" => "Minimal"
  }.freeze

  STYLES_2D = [
    { key: "flat", label: "Modern Flat", category: "business" },
    { key: "biz", label: "Professional", category: "business" },
    { key: "cartoon", label: "Cartoon", category: "creative" },
    { key: "minimal", label: "Minimal Line", category: "minimal" },
    { key: "pro", label: "Role & Craft", category: "tech" }
  ].freeze

  STYLES_3D = [
    { key: "real", label: "3D Studio", category: "business" },
    { key: "clay", label: "3D Clay", category: "creative" },
    { key: "modern", label: "3D Modern", category: "tech" },
    { key: "biz", label: "3D Executive", category: "business" },
    { key: "min", label: "3D Minimal", category: "minimal" }
  ].freeze

  NAMES_2D = [
    "Aarav Flat", "Maya Flat", "Liam Flat", "Zara Flat", "Noah Flat",
    "Priya Flat", "Ethan Flat", "Nadia Flat", "Leo Flat", "Sana Flat",
    "Arjun Exec", "Claire Exec", "Rohan Exec", "Elena Exec", "Omar Exec",
    "Hannah Exec", "Vikram Exec", "Sofia Exec", "David Exec", "Meera Exec",
    "Max Spark", "Luna Pop", "Sam Sunny", "Mira Joy", "Kian Wave",
    "Tia Mint", "Adi Dash", "Eva Bloom", "Ben Cozy", "Nia Smile",
    "Mono Ink", "Mono Slate", "Mono Teal", "Mono Sand", "Mono Cobalt",
    "Mono Plum", "Mono Sage", "Mono Amber", "Mono Coral", "Mono Mist",
    "Dev Coder", "Dr. Care", "Adv. Legal", "Chef Bistro", "Arch CAD",
    "Photo Lens", "Edu Mentor", "Fit Coach", "Mktg Lead", "Biz Advisor"
  ].freeze

  NAMES_3D = [
    "Studio Arjun", "Studio Maya", "Studio Omar", "Studio Clara", "Studio Kenji",
    "Studio Priya", "Studio Lucas", "Studio Amira", "Studio Daniel", "Studio Sofia",
    "Clay Milo", "Clay Pippa", "Clay Kabir", "Clay Zoe", "Clay Theo",
    "Clay Anaya", "Clay Felix", "Clay Layla", "Clay Oscar", "Clay Rhea",
    "Cyber Neo", "Pixel Aria", "Cloud Dev", "Synth Kai", "Data Nisha",
    "Grid Rafa", "Neon Tara", "Node Zayn", "UX Elena", "AI Vikram",
    "Exec Director", "Exec Founder", "Exec Counsel", "Exec Partner", "Exec CFO",
    "Exec MD", "Exec Architect", "Exec Broker", "Exec Consultant", "Exec Chair",
    "Sculpt Pearl", "Sculpt Obsidian", "Sculpt Cobalt", "Sculpt Jade", "Sculpt Rose",
    "Sculpt Amber", "Sculpt Indigo", "Sculpt Coral", "Sculpt Slate", "Sculpt Aurora"
  ].freeze

  EXTRA_TAGS = [
    "developer coder software it engineer",
    "doctor clinic healthcare medical physician",
    "lawyer advocate legal counsel attorney",
    "chef restaurant bakery cafe food",
    "architect interior designer engineer blueprint",
    "photographer filmmaker camera media studio",
    "teacher professor tutor educator campus",
    "fitness gym trainer coach athlete",
    "marketer growth seo social media agency",
    "consultant finance advisor founder executive"
  ].freeze

  def self.build_catalog
    items = []

    STYLES_2D.each_with_index do |st, si|
      10.times do |i|
        idx = si * 10 + i
        num = format("%02d", i + 1)
        id = "2d-#{st[:key]}-#{num}"
        cat = if st[:key] == "pro"
          case i
          when 0, 4, 8 then "tech"
          when 1 then "healthcare"
          when 3, 5 then "creative"
          else "business"
          end
        else
          st[:category]
        end
        extra = st[:key] == "pro" ? EXTRA_TAGS[i] : "#{st[:label].downcase} flat illustrated portrait"
        items << {
          id: id,
          name: NAMES_2D[idx],
          dimension: "2d",
          style: st[:label],
          category: cat,
          url: "/avatars/#{id}.svg",
          keywords: "2d #{st[:key]} #{st[:label]} #{cat} #{NAMES_2D[idx]} #{extra}".downcase
        }.freeze
      end
    end

    STYLES_3D.each_with_index do |st, si|
      10.times do |i|
        idx = si * 10 + i
        num = format("%02d", i + 1)
        id = "3d-#{st[:key]}-#{num}"
        cat = if st[:key] == "biz" && i == 5
          "healthcare"
        elsif st[:key] == "modern"
          "tech"
        else
          st[:category]
        end
        items << {
          id: id,
          name: NAMES_3D[idx],
          dimension: "3d",
          style: st[:label],
          category: cat,
          url: "/avatars/#{id}.svg",
          keywords: "3d #{st[:key]} #{st[:label]} #{cat} #{NAMES_3D[idx]} sculpted gradient realistic".downcase
        }.freeze
      end
    end

    items.freeze
  end

  ALL = build_catalog
  BY_ID = ALL.index_by { |a| a[:id] }.freeze
  IDS = BY_ID.keys.freeze

  class << self
    def all
      ALL
    end

    def count
      ALL.size
    end

    def find(id)
      BY_ID[id.to_s]
    end

    def valid?(id)
      BY_ID.key?(id.to_s)
    end

    def url_for(id)
      BY_ID.dig(id.to_s, :url)
    end

    def by_dimension(dim)
      ALL.select { |a| a[:dimension] == dim.to_s }
    end

    def categories
      CATEGORIES
    end

    def picker_payload
      ALL.map do |a|
        {
          id: a[:id],
          name: a[:name],
          dimension: a[:dimension],
          style: a[:style],
          category: a[:category],
          url: a[:url]
        }
      end
    end
  end
end
