# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class RowTest < Minitest::Test
  include Galley

  # A bar of buttons 50 tall along the bottom of a screen 400 wide.
  BAR = Box.new(x: 0.0, y: 300.0, width: 400.0, height: 50.0)
  BUTTONS = { back: 80.0, stats: 100.0, play: 120.0 }.freeze

  def test_things_go_side_by_side_each_its_width_and_the_gap_after_the_one_before
    places = Row.new(space: BAR, gap: 10.0).place(BUTTONS)

    assert_equal [40.0, 130.0, 240.0], places.boxes.values.map(&:x)
    assert_equal [Box.new(x: 240.0, y: 300.0, width: 120.0, height: 50.0), true], [places[:play], places.fits?]
  end

  def test_a_row_can_start_at_the_left_of_its_space = assert_equal 0.0, Row.new(space: BAR, gap: 10.0, align: :start).place(BUTTONS)[:back].x

  def test_a_row_centered_on_a_point_is_centered_in_a_space_with_no_width = assert_equal 40.0, Row.new(space: BAR.with(x: 200.0, width: 0.0), gap: 10.0).place(BUTTONS)[:back].x

  def test_a_row_centered_by_its_middle_stays_centered_when_too_wide
    places = Row.new(space: BAR.with(width: 200.0), gap: 10.0).place(BUTTONS)

    assert_equal [-60.0, false], [places[:back].x, places.fits?]
  end

  def test_a_row_centered_only_when_it_fits_starts_at_the_left_when_too_wide = assert_equal 0.0, Row.new(space: BAR.with(width: 200.0), gap: 10.0, align: :center).place(BUTTONS)[:back].x

  def test_widths_too_wide_squeeze_to_fill_the_space_with_their_gaps = assert_equal({ back: 48.0, stats: 60.0, play: 72.0 }, Row.new(space: BAR.with(width: 200.0), gap: 10.0).squeezed(BUTTONS))

  def test_widths_that_fit_stay_as_they_are = assert_equal BUTTONS, Row.new(space: BAR, gap: 10.0).squeezed(BUTTONS)

  def test_a_row_of_nothing_has_no_places = assert_empty Row.new(space: BAR).place({}).boxes
end
