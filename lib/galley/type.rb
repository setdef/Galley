# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Type < Data.define(:ascent, :descent, :cap_height)
    def self.of(font) = new(ascent: font.ascent, descent: font.descent, cap_height: font.cap_height)

    def self.around(types) = new(ascent: most(types, &:ascent), descent: most(types, &:descent), cap_height: most(types, &:cap_height))

    private_class_method def self.most(types, &) = types.map(&).max

    def caps(name, width: 0.0, gap: 0.0) = Block.new(name:, height: cap_height, gap:, width:)

    def line(name, width: 0.0, gap: 0.0) = Block.new(name:, height: ascent + descent, gap:, width:)

    def baseline(line) = line.y + ascent

    def middle(baseline) = baseline - ((ascent - descent) / 2.0)

    def line_box(across, baseline) = Box.of(across, Span.about(baseline, ascent, descent))

    def caps_box(across, baseline) = Box.of(across, Span.about(baseline, cap_height, 0.0))
  end
end
