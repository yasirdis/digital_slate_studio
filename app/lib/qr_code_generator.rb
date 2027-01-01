# frozen_string_literal: true

require "zlib"

# Pure-Ruby ISO/IEC 18004 QR Code encoder (Byte mode, Error Correction Level L, Versions 1..10).
# Outputs real, scannable QR codes as crisp SVG or valid RGBA/Grayscale PNG with ZERO external gems.
module QrCodeGenerator
  # Version capacities (total data codewords, EC codewords per block, blocks, alignment centers) for Level L
  VERSION_SPECS = {
    1  => { size: 21, data: 19,  ec_per_block: 7,  g1_blocks: 1, g1_data: 19,  g2_blocks: 0, g2_data: 0,   align: [] },
    2  => { size: 25, data: 34,  ec_per_block: 10, g1_blocks: 1, g1_data: 34,  g2_blocks: 0, g2_data: 0,   align: [6, 18] },
    3  => { size: 29, data: 55,  ec_per_block: 15, g1_blocks: 1, g1_data: 55,  g2_blocks: 0, g2_data: 0,   align: [6, 22] },
    4  => { size: 33, data: 80,  ec_per_block: 20, g1_blocks: 1, g1_data: 80,  g2_blocks: 0, g2_data: 0,   align: [6, 26] },
    5  => { size: 37, data: 108, ec_per_block: 26, g1_blocks: 1, g1_data: 108, g2_blocks: 0, g2_data: 0,   align: [6, 30] },
    6  => { size: 41, data: 136, ec_per_block: 18, g1_blocks: 2, g1_data: 68,  g2_blocks: 0, g2_data: 0,   align: [6, 34] },
    7  => { size: 45, data: 156, ec_per_block: 20, g1_blocks: 2, g1_data: 78,  g2_blocks: 0, g2_data: 0,   align: [6, 22, 38] },
    8  => { size: 49, data: 194, ec_per_block: 24, g1_blocks: 2, g1_data: 97,  g2_blocks: 0, g2_data: 0,   align: [6, 24, 42] },
    9  => { size: 53, data: 232, ec_per_block: 30, g1_blocks: 2, g1_data: 116, g2_blocks: 0, g2_data: 0,   align: [6, 26, 46] },
    10 => { size: 57, data: 274, ec_per_block: 18, g1_blocks: 2, g1_data: 68,  g2_blocks: 2, g2_data: 69,  align: [6, 28, 50] }
  }.freeze

  VERSION_INFO_BITS = {
    7  => 0x07C94,
    8  => 0x085BC,
    9  => 0x09A99,
    10 => 0x0A4D3
  }.freeze

  # Precomputed Level L format bits for masks 0..7 (already BCH encoded & XORed with 0x5412)
  FORMAT_BITS_L = [
    0x77C4, 0x72F3, 0x7DAA, 0x789D, 0x662F, 0x6318, 0x6C41, 0x6976
  ].freeze

  # Build GF(256) log/exp tables with primitive polynomial 0x11D
  EXP_TABLE = begin
    exp = Array.new(512, 0)
    x = 1
    255.times do |i|
      exp[i] = x
      x <<= 1
      x ^= 0x11D if x >= 256
    end
    (255...512).each { |i| exp[i] = exp[i - 255] }
    exp.freeze
  end

  LOG_TABLE = begin
    log = Array.new(256, 0)
    255.times { |i| log[EXP_TABLE[i]] = i }
    log.freeze
  end

  class << self
    def matrix_for(text)
      bytes = text.to_s.b.bytes
      version = choose_version(bytes.length)
      spec = VERSION_SPECS[version]
      size = spec[:size]

      data_codewords = encode_byte_data(bytes, version, spec[:data])
      final_codewords = interleave_with_ecc(data_codewords, spec)

      best_matrix = nil
      best_penalty = Float::INFINITY

      8.times do |mask|
        mat, reserved = build_base_matrix(version, spec)
        place_data_bits(mat, reserved, final_codewords, size)
        apply_mask(mat, reserved, mask, size)
        write_format_bits(mat, mask, size)
        write_version_bits(mat, version, size) if version >= 7
        penalty = score_matrix(mat, size)
        if penalty < best_penalty
          best_penalty = penalty
          best_matrix = mat
        end
      end

      best_matrix
    end

    def to_svg(text, module_size: 6, quiet_zone: 4, dark: "#0F172A", light: "#FFFFFF")
      mat = matrix_for(text)
      n = mat.size
      total = n + quiet_zone * 2
      dim = total * module_size

      rects = []
      n.times do |r|
        n.times do |c|
          next unless mat[r][c] == 1

          x = (c + quiet_zone) * module_size
          y = (r + quiet_zone) * module_size
          rects << %(<rect x="#{x}" y="#{y}" width="#{module_size}" height="#{module_size}"/>)
        end
      end

      safe_dark = /\A#[0-9A-Fa-f]{6}\z/.match?(dark.to_s) ? dark : "#0F172A"
      safe_light = /\A#[0-9A-Fa-f]{6}\z/.match?(light.to_s) ? light : "#FFFFFF"

      %(<?xml version="1.0" encoding="UTF-8"?>\n) +
        %(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 #{dim} #{dim}" width="#{dim}" height="#{dim}" role="img" aria-label="QR Code" shape-rendering="crispEdges">) +
        %(<rect width="100%" height="100%" fill="#{safe_light}"/>) +
        %(<g fill="#{safe_dark}">#{rects.join}</g></svg>)
    end

    # Renders a valid, crisp grayscale PNG directly with stdlib Zlib (no external libs).
    def to_png(text, module_size: 10, quiet_zone: 4)
      mat = matrix_for(text)
      n = mat.size
      total_modules = n + quiet_zone * 2
      px = total_modules * module_size

      raw_rows = String.new(capacity: (px + 1) * px, encoding: Encoding::BINARY)
      white_row = ("\x00".b + ("\xFF".b * px))

      px.times do |y|
        mr = (y / module_size) - quiet_zone
        if mr < 0 || mr >= n
          raw_rows << white_row
          next
        end
        row_buf = String.new("\x00".b, capacity: px + 1)
        matrix_row = mat[mr]
        px.times do |x|
          mc = (x / module_size) - quiet_zone
          val = (mc >= 0 && mc < n && matrix_row[mc] == 1) ? 0x0F : 0xFF
          row_buf << val.chr
        end
        raw_rows << row_buf
      end

      ihdr = [px, px, 8, 0, 0, 0, 0].pack("NNCCCCC") # 8-bit grayscale
      idat = Zlib::Deflate.deflate(raw_rows, Zlib::BEST_COMPRESSION)

      "\x89PNG\r\n\x1A\n".b +
        png_chunk("IHDR".b, ihdr) +
        png_chunk("IDAT".b, idat) +
        png_chunk("IEND".b, "".b)
    end

    private

    def png_chunk(type, data)
      [data.bytesize].pack("N") + type + data + [Zlib.crc32(type + data)].pack("N")
    end

    def choose_version(byte_len)
      VERSION_SPECS.each do |ver, spec|
        count_bits = ver <= 9 ? 8 : 16
        needed_bits = 4 + count_bits + (byte_len * 8)
        return ver if (needed_bits + 7) / 8 <= spec[:data]
      end
      raise ArgumentError, "URL/text too long for QR code (#{byte_len} bytes; max 271 bytes)."
    end

    def encode_byte_data(bytes, version, capacity)
      bits = []
      push_bits(bits, 0b0100, 4) # Byte mode indicator
      count_bits = version <= 9 ? 8 : 16
      push_bits(bits, bytes.length, count_bits)
      bytes.each { |b| push_bits(bits, b, 8) }

      max_bits = capacity * 8
      terminator_len = [4, max_bits - bits.length].min
      push_bits(bits, 0, terminator_len) if terminator_len > 0
      bits << 0 until (bits.length % 8).zero?

      codewords = bits.each_slice(8).map { |slice| slice.reduce(0) { |acc, b| (acc << 1) | b } }
      pad_bytes = [0xEC, 0x11]
      idx = 0
      while codewords.length < capacity
        codewords << pad_bytes[idx % 2]
        idx += 1
      end
      codewords
    end

    def push_bits(arr, val, len)
      (len - 1).downto(0) { |i| arr << ((val >> i) & 1) }
    end

    def gf_mul(a, b)
      return 0 if a.zero? || b.zero?

      EXP_TABLE[LOG_TABLE[a] + LOG_TABLE[b]]
    end

    def rs_generator(degree)
      poly = [1]
      degree.times do |i|
        next_poly = Array.new(poly.length + 1, 0)
        factor = EXP_TABLE[i]
        poly.each_with_index do |coef, idx|
          next_poly[idx] ^= coef
          next_poly[idx + 1] ^= gf_mul(coef, factor)
        end
        poly = next_poly
      end
      poly
    end

    def rs_remainder(data, ec_len)
      gen = rs_generator(ec_len)
      res = data + Array.new(ec_len, 0)
      data.length.times do |i|
        coef = res[i]
        next if coef.zero?

        gen.each_with_index do |g, j|
          res[i + j] ^= gf_mul(g, coef)
        end
      end
      res.last(ec_len)
    end

    def interleave_with_ecc(data_codewords, spec)
      blocks = []
      ec_blocks = []
      offset = 0

      spec[:g1_blocks].times do
        chunk = data_codewords[offset, spec[:g1_data]]
        offset += spec[:g1_data]
        blocks << chunk
        ec_blocks << rs_remainder(chunk, spec[:ec_per_block])
      end
      spec[:g2_blocks].times do
        chunk = data_codewords[offset, spec[:g2_data]]
        offset += spec[:g2_data]
        blocks << chunk
        ec_blocks << rs_remainder(chunk, spec[:ec_per_block])
      end

      result = []
      max_data = blocks.map(&:length).max
      max_data.times do |i|
        blocks.each { |b| result << b[i] if i < b.length }
      end
      spec[:ec_per_block].times do |i|
        ec_blocks.each { |e| result << e[i] }
      end
      result
    end

    def build_base_matrix(version, spec)
      n = spec[:size]
      mat = Array.new(n) { Array.new(n, 0) }
      reserved = Array.new(n) { Array.new(n, false) }

      place_finder = lambda do |r0, c0|
        (-1..7).each do |dr|
          (-1..7).each do |dc|
            r = r0 + dr
            c = c0 + dc
            next if r < 0 || r >= n || c < 0 || c >= n

            val = if dr.between?(0, 6) && dc.between?(0, 6) &&
                     (dr == 0 || dr == 6 || dc == 0 || dc == 6 || (dr.between?(2, 4) && dc.between?(2, 4)))
                    1
                  else
                    0
                  end
            mat[r][c] = val
            reserved[r][c] = true
          end
        end
      end

      place_finder.call(0, 0)
      place_finder.call(0, n - 7)
      place_finder.call(n - 7, 0)

      # Timing patterns
      (8...(n - 8)).each do |i|
        bit = i.even? ? 1 : 0
        mat[6][i] = bit
        reserved[6][i] = true
        mat[i][6] = bit
        reserved[i][6] = true
      end

      # Alignment patterns
      centers = spec[:align]
      centers.each do |cr|
        centers.each do |cc|
          next if reserved[cr][cc]

          (-2..2).each do |dr|
            (-2..2).each do |dc|
              val = (dr.abs == 2 || dc.abs == 2 || (dr == 0 && dc == 0)) ? 1 : 0
              mat[cr + dr][cc + dc] = val
              reserved[cr + dr][cc + dc] = true
            end
          end
        end
      end

      # Dark module
      mat[4 * version + 9][8] = 1
      reserved[4 * version + 9][8] = true

      # Reserve format info areas
      (0..8).each do |i|
        reserved[8][i] = true
        reserved[i][8] = true
      end
      (n - 8...n).each do |i|
        reserved[8][i] = true
      end
      (n - 7...n).each do |i|
        reserved[i][8] = true
      end

      # Reserve version info areas for v >= 7
      if version >= 7
        6.times do |i|
          3.times do |j|
            reserved[i][n - 11 + j] = true
            reserved[n - 11 + j][i] = true
          end
        end
      end

      [mat, reserved]
    end

    def place_data_bits(mat, reserved, codewords, size)
      bits = []
      codewords.each { |cw| push_bits(bits, cw, 8) }

      bit_idx = 0
      dir = -1
      col = size - 1
      while col > 0
        col -= 1 if col == 6
        row = dir == -1 ? size - 1 : 0
        while row >= 0 && row < size
          [col, col - 1].each do |c|
            next if reserved[row][c]

            mat[row][c] = bit_idx < bits.length ? bits[bit_idx] : 0
            bit_idx += 1
          end
          row += dir
        end
        dir = -dir
        col -= 2
      end
    end

    def apply_mask(mat, reserved, mask, size)
      size.times do |r|
        size.times do |c|
          next if reserved[r][c]

          flip = case mask
                 when 0 then (r + c).even?
                 when 1 then r.even?
                 when 2 then (c % 3).zero?
                 when 3 then ((r + c) % 3).zero?
                 when 4 then (((r / 2) + (c / 3)) % 2).zero?
                 when 5 then ((r * c) % 2) + ((r * c) % 3) == 0
                 when 6 then (((r * c) % 2) + ((r * c) % 3)).even?
                 when 7 then (((r + c) % 2) + ((r * c) % 3)).even?
                 end
          mat[r][c] ^= 1 if flip
        end
      end
    end

    def write_format_bits(mat, mask, size)
      bits = FORMAT_BITS_L[mask]
      15.times do |i|
        bit = (bits >> i) & 1
        # First copy
        if i < 6
          mat[i][8] = bit
        elsif i < 8
          mat[i + 1][8] = bit
        else
          mat[size - 15 + i][8] = bit
        end

        # Second copy
        if i < 8
          mat[8][size - i - 1] = bit
        elsif i < 9
          mat[8][15 - i] = bit
        else
          mat[8][15 - i - 1] = bit
        end
      end
    end

    def write_version_bits(mat, version, size)
      bits = VERSION_INFO_BITS[version]
      return unless bits

      18.times do |i|
        bit = (bits >> i) & 1
        r = i / 3
        c = size - 11 + (i % 3)
        mat[r][c] = bit
        mat[c][r] = bit
      end
    end

    def score_matrix(mat, size)
      penalty = 0

      # Rule 1: runs of 5+ same color
      size.times do |r|
        run = 1
        (1...size).each do |c|
          if mat[r][c] == mat[r][c - 1]
            run += 1
          else
            penalty += run - 2 if run >= 5
            run = 1
          end
        end
        penalty += run - 2 if run >= 5
      end

      size.times do |c|
        run = 1
        (1...size).each do |r|
          if mat[r][c] == mat[r - 1][c]
            run += 1
          else
            penalty += run - 2 if run >= 5
            run = 1
          end
        end
        penalty += run - 2 if run >= 5
      end

      # Rule 2: 2x2 blocks
      (size - 1).times do |r|
        (size - 1).times do |c|
          v = mat[r][c]
          penalty += 3 if v == mat[r][c + 1] && v == mat[r + 1][c] && v == mat[r + 1][c + 1]
        end
      end

      # Rule 4: dark module balance
      dark = mat.sum { |row| row.sum }
      pct = (dark * 100.0) / (size * size)
      penalty += ((pct - 50).abs / 5).floor * 10
      penalty
    end
  end
end
