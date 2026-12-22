# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class WrapTest < Minitest::Test
  include Galley

  # Monospaced type, 10 units a character, in a room 100 wide.
  MONO = Wrap.within(100) { it.size * 10 }

  def test_words_fill_each_line_as_far_as_they_fit = assert_equal ["Pop the", "dots", "before the", "clock runs", "out."], MONO.lines("Pop the dots before the clock runs out.")

  def test_spaces_between_words_become_one = assert_equal ["Pop the", "dots"], MONO.lines("  Pop   the\n dots ")

  def test_a_word_too_wide_stands_alone_on_its_line = assert_equal %w[a supercalifragilistic b], MONO.lines("a supercalifragilistic b")

  def test_no_words_make_no_lines = assert_empty MONO.lines("   ")

  def test_balanced_lines_are_as_few_as_filled_ones_but_as_even_as_they_can_be = assert_equal ["Pop the dots before", "the clock runs out."], Wrap.within(200) { it.size * 10 }.balanced("Pop the dots before the clock runs out.")

  def test_one_line_needs_no_balancing = assert_equal ["Pop!"], MONO.balanced("Pop!")

  def test_lines_too_even_to_improve_stay_as_they_are = assert_equal %w[ab cd], Wrap.within(2, &:size).balanced("ab cd")

  def test_a_word_too_wide_breaks_where_it_reaches_the_edge = assert_equal %w[a supercalif ragilistic b], MONO.broken("a supercalifragilistic b")

  def test_a_character_too_wide_by_itself_still_starts_a_line = assert_equal %w[W W], Wrap.within(5) { it.size * 10 }.broken("WW")

  def test_a_hanging_line_keeps_its_indent_on_every_line_it_breaks_into = assert_equal ["  Permission is", "  granted"], MONO.with(room: 170).hanging("  Permission is granted")
end
