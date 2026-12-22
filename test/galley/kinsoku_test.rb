# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class KinsokuTest < Minitest::Test
  Kinsoku = Galley::Kinsoku

  # A font that breaks a line after every fourth character.
  FOURS = -> (text) { text.scan(/.{1,4}/m) }

  def test_lines_that_break_well_stay_as_the_font_breaks_them = assert_equal %w[カード を引く], Kinsoku.lines("カードを引く") { it.scan(/.{1,3}/m) }

  def test_closing_punctuation_never_starts_a_line_so_the_line_before_carries_its_last_character_over = assert_equal %w[カードを 1枚引 く。], Kinsoku.lines("カードを1枚引く。", &FOURS)

  def test_opening_punctuation_never_ends_a_line = assert_equal %w[山の 「剣」], Kinsoku.lines("山の「剣」") { it.scan(/.{1,3}/m) }

  def test_a_line_of_one_character_is_never_emptied = assert_equal %w[「 剣], Kinsoku.lines("「剣") { it.scan(/.{1}/m) }

  def test_no_text_makes_no_lines = assert_empty Kinsoku.lines("", &FOURS)
end
