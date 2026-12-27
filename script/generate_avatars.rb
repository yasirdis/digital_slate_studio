# frozen_string_literal: true

# Generates 100 original, locally stored 2D & 3D SVG avatars under public/avatars/.
# Run: ruby script/generate_avatars.rb
require "fileutils"

OUT_DIR = File.expand_path("../public/avatars", __dir__)
FileUtils.mkdir_p(OUT_DIR)

SKIN_TONES = [
  { base: "#FDE2CF", light: "#FFF3EA", dark: "#E4B89B", blush: "#F6A6A6" },
  { base: "#F2C9AC", light: "#FFE3CF", dark: "#CF9B78", blush: "#EC9A9A" },
  { base: "#E2B189", light: "#F5CDA9", dark: "#BC855E", blush: "#DF8B82" },
  { base: "#CF9668", light: "#E5B48B", dark: "#A36B42", blush: "#C9756B" },
  { base: "#B87A50", light: "#D49B72", dark: "#8C5430", blush: "#B56256" },
  { base: "#9C613B", light: "#BD8058", dark: "#724020", blush: "#9B5044" },
  { base: "#7D4A2C", light: "#9E6644", dark: "#573019", blush: "#874337" },
  { base: "#613821", light: "#825236", dark: "#3E2111", blush: "#6E352A" }
].freeze

HAIR_COLORS = [
  { main: "#1C1917", hi: "#44403C", lo: "#09090B" },
  { main: "#3B2314", hi: "#6B4226", lo: "#1F1108" },
  { main: "#6D3B1A", hi: "#9B5E34", lo: "#42210B" },
  { main: "#A16207", hi: "#CA8A04", lo: "#713F12" },
  { main: "#7C2D12", hi: "#B45309", lo: "#431407" },
  { main: "#334155", hi: "#64748B", lo: "#0F172A" },
  { main: "#94A3B8", hi: "#CBD5E1", lo: "#475569" },
  { main: "#1E1B4B", hi: "#4338CA", lo: "#0F0C29" }
].freeze

BG_PALETTES_2D = [
  ["#DBEAFE", "#93C5FD"], ["#D1FAE5", "#6EE7B7"], ["#FCE7F3", "#F9A8D4"],
  ["#FEF3C7", "#FCD34D"], ["#E0E7FF", "#A5B4FC"], ["#CCFBF1", "#5EEAD4"],
  ["#FFEDD5", "#FDBA74"], ["#EDE9FE", "#C4B5FD"], ["#F1F5F9", "#CBD5E1"],
  ["#FEE2E2", "#FCA5A5"]
].freeze

BG_PALETTES_3D = [
  ["#1E293B", "#3B82F6", "#0F172A"], ["#064E3B", "#14B8A6", "#022C22"],
  ["#312E81", "#8B5CF6", "#1E1B4B"], ["#4C0519", "#F43F5E", "#1F0510"],
  ["#451A03", "#F59E0B", "#1C0A01"], ["#0C4A6E", "#38BDF8", "#082F49"],
  ["#1E1038", "#EC4899", "#0D061C"], ["#18181B", "#64748B", "#09090B"],
  ["#14532D", "#22C55E", "#052E16"], ["#3B0764", "#A855F7", "#1B0330"]
].freeze

OUTFIT_COLORS = [
  ["#0F172A", "#2563EB"], ["#1E3A8A", "#38BDF8"], ["#065F46", "#14B8A6"],
  ["#7C2D12", "#F59E0B"], ["#831843", "#EC4899"], ["#3730A3", "#818CF8"],
  ["#334155", "#94A3B8"], ["#991B1B", "#F87171"], ["#155E75", "#22D3EE"],
  ["#44403C", "#D6D3D1"]
].freeze

def render_hair_back(style, hc)
  case style
  when :long
    %(<path d="M58 92 C54 148 58 176 74 186 L126 186 C142 176 146 148 142 92 Z" fill="#{hc[:lo]}"/>)
  when :bob
    %(<path d="M59 88 C56 126 62 146 76 150 L124 150 C138 146 144 126 141 88 Z" fill="#{hc[:lo]}"/>)
  when :afro
    %(<circle cx="100" cy="84" r="46" fill="#{hc[:lo]}"/>)
  when :bun
    %(<circle cx="100" cy="40" r="19" fill="#{hc[:main]}"/>)
  when :ponytail
    %(<path d="M132 76 C158 84 158 128 144 146 C140 124 136 106 128 96 Z" fill="#{hc[:lo]}"/>)
  when :hijab
    %(<path d="M55 96 C54 52 72 34 100 34 C128 34 146 52 145 96 L154 176 C132 192 68 192 46 176 Z" fill="#{hc[:main]}"/>)
  else
    ""
  end
end

def render_hair_front(style, hc, is_3d:)
  fill = is_3d ? "url(#hg)" : hc[:main]
  shine = is_3d ? %(<path d="M74 60 C84 50 112 49 124 58" fill="none" stroke="#{hc[:hi]}" stroke-width="5" stroke-linecap="round" opacity="0.5"/>) : ""
  case style
  when :short
    %(<path d="M65 86 C64 56 80 42 100 42 C122 42 136 56 135 86 C131 69 120 62 100 62 C82 62 70 70 65 86 Z" fill="#{fill}"/>#{shine})
  when :part
    %(<path d="M64 88 C62 54 78 40 103 40 C124 40 137 54 136 86 C132 70 118 60 98 63 C82 65 72 72 64 88 Z" fill="#{fill}"/>#{shine})
  when :curly
    %(<path d="M62 88 C56 64 68 42 94 40 C118 38 139 52 138 86 C132 70 118 63 102 64 C84 65 72 72 62 88 Z" fill="#{fill}"/>
      <circle cx="72" cy="56" r="10" fill="#{fill}"/><circle cx="88" cy="48" r="11" fill="#{fill}"/>
      <circle cx="108" cy="47" r="11" fill="#{fill}"/><circle cx="124" cy="57" r="10" fill="#{fill}"/>#{shine})
  when :long, :bob
    %(<path d="M63 92 C62 54 80 42 100 42 C122 42 138 56 137 92 C129 70 115 62 98 64 C83 66 72 74 63 92 Z" fill="#{fill}"/>#{shine})
  when :afro
    %(<path d="M58 88 C58 52 76 42 100 42 C124 42 142 52 142 88 C134 70 120 62 100 62 C80 62 66 70 58 88 Z" fill="#{fill}"/>#{shine})
  when :bun, :ponytail
    %(<path d="M65 86 C65 56 80 45 100 45 C120 45 135 56 135 86 C126 68 114 63 100 63 C86 63 74 68 65 86 Z" fill="#{fill}"/>#{shine})
  when :slick
    %(<path d="M65 84 C64 56 76 44 102 43 C124 42 136 56 135 84 C128 66 116 58 98 58 C82 58 72 67 65 84 Z" fill="#{fill}"/>#{shine})
  when :turban
    %(<path d="M58 88 C56 54 74 34 100 34 C126 34 144 54 142 88 C126 68 74 68 58 88 Z" fill="#{fill}"/>
      <path d="M62 68 Q100 48 138 68" fill="none" stroke="#{hc[:hi]}" stroke-width="4" opacity="0.7"/>
      <path d="M60 79 Q100 58 140 79" fill="none" stroke="#{hc[:lo]}" stroke-width="3" opacity="0.6"/>)
  when :hijab
    %(<path d="M62 96 C62 62 78 46 100 46 C122 46 138 62 138 96 C132 68 118 56 100 56 C82 56 68 68 62 96 Z" fill="#{hc[:hi]}" opacity="0.4"/>)
  when :bald
    is_3d ? %(<ellipse cx="90" cy="60" rx="14" ry="7" fill="#FFFFFF" opacity="0.28"/>) : ""
  end
end

def render_outfit(type, oc, is_3d:)
  fill = is_3d ? "url(#og)" : oc[0]
  acc = oc[1]
  case type
  when :blazer
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#{fill}"/>
      <path d="M82 141 L100 184 L118 141 Z" fill="#FFFFFF"/>
      <path d="M96 146 L104 146 L107 182 L100 190 L93 182 Z" fill="#{acc}"/>
      <path d="M82 141 L74 166 L90 170 L100 184" fill="none" stroke="rgba(255,255,255,0.22)" stroke-width="2"/>
      <path d="M118 141 L126 166 L110 170 L100 184" fill="none" stroke="rgba(255,255,255,0.22)" stroke-width="2"/>)
  when :doctor
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#F8FAFC"/>
      <path d="M82 140 L100 182 L118 140 Z" fill="#{acc}"/>
      <path d="M74 146 C72 168 78 178 86 180 M126 146 C128 168 122 178 114 180" fill="none" stroke="#334155" stroke-width="4" stroke-linecap="round"/>
      <circle cx="86" cy="180" r="6" fill="#0D9488" stroke="#FFFFFF" stroke-width="2"/>)
  when :hoodie
    %(<path d="M36 200 C40 156 62 138 100 138 C138 138 160 156 164 200 Z" fill="#{fill}"/>
      <path d="M76 142 C82 158 118 158 124 142" fill="none" stroke="#{acc}" stroke-width="4" stroke-linecap="round"/>
      <line x1="88" y1="154" x2="88" y2="176" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round" opacity="0.8"/>
      <line x1="112" y1="154" x2="112" y2="176" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round" opacity="0.8"/>)
  when :turtleneck
    %(<path d="M38 200 C42 158 64 142 100 142 C136 142 158 158 162 200 Z" fill="#{fill}"/>
      <rect x="81" y="130" width="38" height="22" rx="10" fill="#{fill}" stroke="rgba(255,255,255,0.16)" stroke-width="1.5"/>)
  when :chef
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#FFFFFF"/>
      <path d="M84 140 L100 158 L116 140" fill="none" stroke="#CBD5E1" stroke-width="3"/>
      <circle cx="94" cy="168" r="2.5" fill="#334155"/><circle cx="106" cy="168" r="2.5" fill="#334155"/>
      <circle cx="94" cy="180" r="2.5" fill="#334155"/><circle cx="106" cy="180" r="2.5" fill="#334155"/>)
  when :kurta
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#{fill}"/>
      <rect x="92" y="140" width="16" height="36" rx="4" fill="rgba(255,255,255,0.18)"/>
      <circle cx="100" cy="150" r="2" fill="#{acc}"/><circle cx="100" cy="160" r="2" fill="#{acc}"/><circle cx="100" cy="170" r="2" fill="#{acc}"/>)
  when :legal
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#0F172A"/>
      <path d="M90 142 L97 142 L97 170 L90 166 Z M103 142 L110 142 L110 166 L103 170 Z" fill="#FFFFFF"/>)
  when :sweater
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#{fill}"/>
      <path d="M78 142 L100 166 L122 142" fill="#FFFFFF" opacity="0.9"/>
      <path d="M52 178 Q100 164 148 178" fill="none" stroke="#{acc}" stroke-width="5" opacity="0.8"/>)
  else
    %(<path d="M36 200 C40 156 62 140 100 140 C138 140 160 156 164 200 Z" fill="#{fill}"/>
      <path d="M84 140 Q100 158 116 140" fill="#FFFFFF" opacity="0.9"/>
      <rect x="116" y="160" width="16" height="10" rx="3" fill="#{acc}" opacity="0.9"/>)
  end
end

def render_accessory(acc, color)
  case acc
  when :round_glasses
    %(<g fill="none" stroke="#1E293B" stroke-width="3">
      <circle cx="85" cy="96" r="11"/><circle cx="115" cy="96" r="11"/>
      <line x1="96" y1="96" x2="104" y2="96"/>
    </g>)
  when :square_glasses
    %(<g fill="rgba(255,255,255,0.12)" stroke="#0F172A" stroke-width="3">
      <rect x="73" y="87" width="23" height="17" rx="4"/><rect x="104" y="87" width="23" height="17" rx="4"/>
      <line x1="96" y1="94" x2="104" y2="94"/>
    </g>)
  when :sunglasses
    %(<g fill="#0F172A" stroke="#334155" stroke-width="2">
      <rect x="72" y="87" width="25" height="17" rx="5"/><rect x="103" y="87" width="25" height="17" rx="5"/>
      <line x1="97" y1="93" x2="103" y2="93"/>
      <line x1="77" y1="91" x2="83" y2="97" stroke="rgba(255,255,255,0.4)" stroke-width="2"/>
      <line x1="108" y1="91" x2="114" y2="97" stroke="rgba(255,255,255,0.4)" stroke-width="2"/>
    </g>)
  when :headset
    %(<g>
      <path d="M62 94 C62 56 138 56 138 94" fill="none" stroke="#{color}" stroke-width="4.5"/>
      <rect x="56" y="88" width="11" height="22" rx="5" fill="#1E293B"/>
      <rect x="133" y="88" width="11" height="22" rx="5" fill="#1E293B"/>
      <path d="M138 106 Q128 122 108 119" fill="none" stroke="#1E293B" stroke-width="3" stroke-linecap="round"/>
      <circle cx="107" cy="119" r="3" fill="#{color}"/>
    </g>)
  when :earrings
    %(<circle cx="64" cy="111" r="3.5" fill="#FACC15"/><circle cx="136" cy="111" r="3.5" fill="#FACC15"/>)
  when :hardhat
    %(<g>
      <path d="M60 72 C62 44 138 44 140 72 Z" fill="#FACC15"/>
      <rect x="54" y="69" width="92" height="7" rx="3.5" fill="#EAB308"/>
      <rect x="95" y="47" width="10" height="22" rx="3" fill="#FEF08A" opacity="0.7"/>
    </g>)
  when :chef_hat
    %(<g fill="#FFFFFF" stroke="#CBD5E1" stroke-width="2">
      <circle cx="80" cy="44" r="14"/><circle cx="100" cy="36" r="17"/><circle cx="120" cy="44" r="14"/>
      <rect x="70" y="48" width="60" height="18" rx="4"/>
    </g>)
  when :grad_cap
    %(<g>
      <polygon points="100,26 146,44 100,62 54,44" fill="#0F172A"/>
      <rect x="76" y="49" width="48" height="12" rx="3" fill="#1E293B"/>
      <line x1="138" y1="47" x2="138" y2="70" stroke="#FACC15" stroke-width="2.5"/>
      <circle cx="138" cy="72" r="3" fill="#FACC15"/>
    </g>)
  else
    ""
  end
end

def render_beard(type, hc)
  case type
  when :beard
    %(<path d="M69 102 C69 124 80 135 100 135 C120 135 131 124 131 102 C126 112 117 116 100 116 C83 116 74 112 69 102 Z" fill="#{hc[:main]}" opacity="0.92"/>)
  when :stubble
    %(<path d="M72 106 C74 124 84 132 100 132 C116 132 126 124 128 106 C122 114 113 118 100 118 C87 118 78 114 72 106 Z" fill="#{hc[:main]}" opacity="0.28"/>)
  when :mustache
    %(<path d="M84 110 Q93 105 100 110 Q107 105 116 110 Q109 115 100 113 Q91 115 84 110 Z" fill="#{hc[:main]}"/>)
  else
    ""
  end
end

def render_expression(type, is_3d:)
  eye_hi = is_3d ? %(<circle cx="87" cy="93.5" r="2.2" fill="#FFFFFF"/><circle cx="117" cy="93.5" r="2.2" fill="#FFFFFF"/>) : ""
  case type
  when :grin
    %(<circle cx="85" cy="95" r="4.2" fill="#0F172A"/><circle cx="115" cy="95" r="4.2" fill="#0F172A"/>#{eye_hi}
      <path d="M86 112 Q100 126 114 112 Z" fill="#FFFFFF" stroke="#7C2D12" stroke-width="1.5"/>)
  when :calm
    %(<circle cx="85" cy="95" r="3.8" fill="#0F172A"/><circle cx="115" cy="95" r="3.8" fill="#0F172A"/>#{eye_hi}
      <path d="M89 115 Q100 121 111 115" fill="none" stroke="#6B3A2A" stroke-width="3" stroke-linecap="round"/>)
  when :wink
    %(<circle cx="85" cy="95" r="4" fill="#0F172A"/><path d="M109 95 Q115 90 121 95" fill="none" stroke="#0F172A" stroke-width="3" stroke-linecap="round"/>
      <path d="M88 114 Q100 124 112 114" fill="none" stroke="#6B3A2A" stroke-width="3" stroke-linecap="round"/>)
  else
    %(<circle cx="85" cy="95" r="4" fill="#0F172A"/><circle cx="115" cy="95" r="4" fill="#0F172A"/>#{eye_hi}
      <path d="M87 113 Q100 123 113 113" fill="none" stroke="#6B3A2A" stroke-width="3.2" stroke-linecap="round"/>)
  end
end

def write_avatar(id:, is_3d:, style_key:, i:, skin:, hair:, bg:, outfit:, hair_style:, outfit_type:, acc:, beard:, expr:)
  defs = if is_3d
    bg_mid = bg[1]
    <<~DEFS
      <defs>
        <radialGradient id="bg" cx="35%" cy="25%" r="85%">
          <stop offset="0%" stop-color="#{bg_mid}"/>
          <stop offset="55%" stop-color="#{bg[0]}"/>
          <stop offset="100%" stop-color="#{bg[2]}"/>
        </radialGradient>
        <radialGradient id="sk" cx="38%" cy="32%" r="68%">
          <stop offset="0%" stop-color="#{skin[:light]}"/>
          <stop offset="58%" stop-color="#{skin[:base]}"/>
          <stop offset="100%" stop-color="#{skin[:dark]}"/>
        </radialGradient>
        <linearGradient id="hg" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" stop-color="#{hair[:hi]}"/>
          <stop offset="55%" stop-color="#{hair[:main]}"/>
          <stop offset="100%" stop-color="#{hair[:lo]}"/>
        </linearGradient>
        <linearGradient id="og" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" stop-color="#{outfit[1]}"/>
          <stop offset="100%" stop-color="#{outfit[0]}"/>
        </linearGradient>
        <radialGradient id="glow" cx="50%" cy="50%" r="50%">
          <stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.35"/>
          <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>
        </radialGradient>
        <filter id="ds" x="-15%" y="-15%" width="130%" height="135%">
          <feDropShadow dx="0" dy="6" stdDeviation="6" flood-color="#000000" flood-opacity="0.3"/>
        </filter>
      </defs>
    DEFS
  else
    <<~DEFS
      <defs>
        <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" stop-color="#{bg[0]}"/>
          <stop offset="100%" stop-color="#{bg[1]}"/>
        </linearGradient>
      </defs>
    DEFS
  end

  minimal_stroke = (!is_3d && style_key == "minimal") ? 'stroke="#1E293B" stroke-width="2.6"' : ""
  face_fill = is_3d ? "url(#sk)" : skin[:base]
  ear_fill = is_3d ? "url(#sk)" : skin[:dark]
  group_filter = is_3d ? 'filter="url(#ds)"' : ""
  backdrop_decor = if is_3d
    %(<circle cx="100" cy="86" r="76" fill="url(#glow)"/>
      <circle cx="148" cy="48" r="24" fill="#{bg[1]}" opacity="0.22"/>
      <circle cx="48" cy="146" r="18" fill="#FFFFFF" opacity="0.1"/>)
  elsif style_key == "cartoon"
    %(<circle cx="42" cy="48" r="14" fill="#FFFFFF" opacity="0.45"/>
      <circle cx="162" cy="54" r="10" fill="#FFFFFF" opacity="0.4"/>
      <circle cx="152" cy="142" r="18" fill="#FFFFFF" opacity="0.25"/>)
  elsif style_key == "flat" || style_key == "biz"
    %(<circle cx="100" cy="108" r="70" fill="#FFFFFF" opacity="0.32"/>)
  else
    %(<circle cx="100" cy="100" r="82" fill="none" stroke="rgba(15,23,42,0.08)" stroke-width="2"/>)
  end

  brows = %(<path d="M74 84 Q85 78 94 83" fill="none" stroke="#{hair[:lo]}" stroke-width="3.2" stroke-linecap="round"/>
            <path d="M106 83 Q115 78 126 84" fill="none" stroke="#{hair[:lo]}" stroke-width="3.2" stroke-linecap="round"/>)
  blush = %(<ellipse cx="75" cy="106" rx="7" ry="4" fill="#{skin[:blush]}" opacity="#{is_3d ? 0.55 : 0.4}"/>
            <ellipse cx="125" cy="106" rx="7" ry="4" fill="#{skin[:blush]}" opacity="#{is_3d ? 0.55 : 0.4}"/>)
  nose = is_3d ? %(<path d="M98 98 Q95 106 100 107 Q105 106 102 98" fill="#{skin[:dark]}" opacity="0.45"/>) : %(<path d="M100 98 L98 106 L103 106" fill="none" stroke="#{skin[:dark]}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>)
  spec_hi = is_3d ? %(<ellipse cx="86" cy="70" rx="14" ry="8" fill="#FFFFFF" opacity="0.2"/>) : ""

  svg = <<~SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200" role="img" aria-label="#{id}">
      #{defs}
      <rect width="200" height="200" rx="0" fill="url(#bg)"/>
      #{backdrop_decor}
      <g #{group_filter}>
        #{render_hair_back(hair_style, hair)}
        #{render_outfit(outfit_type, outfit, is_3d: is_3d)}
        <rect x="87" y="122" width="26" height="26" rx="10" fill="#{skin[:dark]}" #{minimal_stroke}/>
        <ellipse cx="64" cy="98" rx="8" ry="11" fill="#{ear_fill}" #{minimal_stroke}/>
        <ellipse cx="136" cy="98" rx="8" ry="11" fill="#{ear_fill}" #{minimal_stroke}/>
        <rect x="65" y="54" width="70" height="80" rx="34" fill="#{face_fill}" #{minimal_stroke}/>
        #{spec_hi}
        #{render_beard(beard, hair)}
        #{blush}
        #{brows}
        #{nose}
        #{render_expression(expr, is_3d: is_3d)}
        #{render_hair_front(hair_style, hair, is_3d: is_3d)}
        #{render_accessory(acc, outfit[1])}
      </g>
    </svg>
  SVG

  File.write(File.join(OUT_DIR, "#{id}.svg"), svg.gsub(/\n\s+/, "\n").strip + "\n")
end

HAIR_STYLES = %i[short part curly long bob afro bun ponytail slick turban hijab bald].freeze
OUTFIT_TYPES = %i[blazer shirt hoodie turtleneck sweater kurta doctor legal chef].freeze
ACCESSORIES = %i[none round_glasses square_glasses sunglasses headset earrings none none hardhat chef_hat grad_cap].freeze
BEARDS = %i[none none stubble beard mustache none none].freeze
EXPRESSIONS = %i[smile calm grin wink].freeze

# 50 x 2D Avatars
%w[flat biz cartoon minimal pro].each_with_index do |style_key, si|
  10.times do |i|
    id = "2d-#{style_key}-#{format('%02d', i + 1)}"
    seed = si * 13 + i
    hair_style = HAIR_STYLES[(seed + i) % HAIR_STYLES.size]
    outfit_type = case style_key
    when "biz" then i.even? ? :blazer : :sweater
    when "pro"
      %i[hoodie doctor legal chef shirt shirt sweater hoodie blazer blazer][i]
    when "cartoon" then %i[hoodie sweater shirt hoodie shirt][i % 5]
    else OUTFIT_TYPES[(seed) % 6]
    end
    acc = if style_key == "pro"
      case i
      when 0 then :headset
      when 1 then :round_glasses
      when 2 then :square_glasses
      when 3 then :chef_hat
      when 4 then :hardhat
      when 5 then :sunglasses
      when 6 then :grad_cap
      else :round_glasses
      end
    else
      ACCESSORIES[(seed) % 6]
    end
    beard = %i[long bob bun ponytail hijab].include?(hair_style) ? :none : BEARDS[(seed) % BEARDS.size]

    write_avatar(
      id: id,
      is_3d: false,
      style_key: style_key,
      i: i,
      skin: SKIN_TONES[(seed) % SKIN_TONES.size],
      hair: HAIR_COLORS[(seed * 3 + 1) % HAIR_COLORS.size],
      bg: BG_PALETTES_2D[(i + si * 2) % BG_PALETTES_2D.size],
      outfit: OUTFIT_COLORS[(i + si) % OUTFIT_COLORS.size],
      hair_style: hair_style,
      outfit_type: outfit_type,
      acc: acc,
      beard: beard,
      expr: EXPRESSIONS[(seed) % EXPRESSIONS.size]
    )
  end
end

# 50 x 3D Avatars
%w[real clay modern biz min].each_with_index do |style_key, si|
  10.times do |i|
    id = "3d-#{style_key}-#{format('%02d', i + 1)}"
    seed = (si + 5) * 11 + i
    hair_style = HAIR_STYLES[(seed + 3) % HAIR_STYLES.size]
    outfit_type = case style_key
    when "biz" then i == 5 ? :doctor : :blazer
    when "modern" then i.even? ? :hoodie : :turtleneck
    when "clay" then i.even? ? :sweater : :hoodie
    when "min" then :turtleneck
    else OUTFIT_TYPES[(seed + 1) % 6]
    end
    acc = case style_key
    when "modern" then i.even? ? :headset : :sunglasses
    when "biz" then i % 3 == 0 ? :square_glasses : :none
    else ACCESSORIES[(seed + 2) % 6]
    end
    beard = %i[long bob bun ponytail hijab].include?(hair_style) ? :none : BEARDS[(seed + 1) % BEARDS.size]

    write_avatar(
      id: id,
      is_3d: true,
      style_key: style_key,
      i: i,
      skin: SKIN_TONES[(seed + 2) % SKIN_TONES.size],
      hair: HAIR_COLORS[(seed * 2 + 3) % HAIR_COLORS.size],
      bg: BG_PALETTES_3D[(i + si * 3) % BG_PALETTES_3D.size],
      outfit: OUTFIT_COLORS[(i + si * 2 + 1) % OUTFIT_COLORS.size],
      hair_style: hair_style,
      outfit_type: outfit_type,
      acc: acc,
      beard: beard,
      expr: EXPRESSIONS[(seed + 1) % EXPRESSIONS.size]
    )
  end
end

puts "Generated #{Dir.glob(File.join(OUT_DIR, '*.svg')).size} avatars in #{OUT_DIR}"
