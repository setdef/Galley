# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class SizesTest < Minitest::Test
  include Galley

  # A heading 12 units wide for each unit of its type size, in a room 300
  # wide.
  FITS = -> (size) { size * 12 <= 300 }

  def test_type_shrinks_by_whole_sizes_until_it_fits = assert_equal 25, Shrink.new(from: 40, least: 12).size(&FITS)

  def test_type_that_fits_stays_as_it_is = assert_equal 20, Shrink.new(from: 20, least: 12).size(&FITS)

  def test_type_shrinks_no_further_than_the_least_size = assert_equal 30, Shrink.new(from: 40, least: 30).size(&FITS)

  def test_a_size_that_fits_is_none_when_even_the_least_is_too_large = assert_equal [25, nil], [Shrink.new(from: 40, least: 12).fitting(&FITS), Shrink.new(from: 40, least: 30).fitting(&FITS)]

  def test_the_largest_of_the_sizes_allowed_at_which_a_line_fits_its_room = assert_equal 66, Shrink.largest(72.downto(24)) { Line.of(Fonts::Sans.new(it), "Game over").fits?(300.0) }

  def test_the_largest_size_that_fits_is_found_whatever_order_the_sizes_come_in = assert_equal 20, Shrink.largest([12, 40, 20], &FITS)

  def test_the_largest_size_that_fits_is_none_when_no_size_allowed_fits = assert_nil Shrink.largest([40, 30], &FITS)

  def test_type_grows_by_whole_sizes_while_the_next_size_fits = assert_equal 25, Grow.new(from: 10, most: 200).size(&FITS)

  def test_type_grows_no_further_than_the_most = assert_equal 18, Grow.new(from: 10, most: 18).size(&FITS)
end
