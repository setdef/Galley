# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Fonts for the tests, each an object with the four methods galley measures
# text through (Galley::_Font), as a Font of Fount has them.
module Fonts
  # A sans serif at a size: every character half the size wide, its lines
  # reaching three quarters of the size above the baseline and a quarter
  # below, its capitals five eighths of the size tall. Its measures are
  # fractions of a power of two, so the sums in the tests come out exact.
  Sans = Data.define(:size) do
    def ascent = size * 0.75

    def descent = size * 0.25

    def cap_height = size * 0.625

    def width(text) = text.size * size * 0.5
  end

  # A font measured as given, every character +advance+ wide.
  Measured = Data.define(:ascent, :descent, :cap_height, :advance) do
    def width(text) = text.size * advance
  end

  # A font that notes in +measured+ each text it measures.
  Counting = Data.define(:measured) do
    def ascent = 1.0

    def descent = 0.0

    def cap_height = 1.0

    def width(text) = (measured << text).size.to_f
  end

  # A terminal, which measures in its columns and rows: a line is one row
  # tall, its capitals fill the row, and a wide character, such as a kana
  # or a kanji, takes two columns.
  Terminal = Data.define do
    def ascent = 1.0

    def descent = 0.0

    def cap_height = 1.0

    def width(text) = text.each_char.sum { it.match?(/[\p{Han}\p{Hiragana}\p{Katakana}ー]/) ? 2.0 : 1.0 }
  end
end
