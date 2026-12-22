# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class TypeTest < Minitest::Test
  include Galley

  # Bold type 100 units tall, as a font measured it.
  BOLD = Type.new(ascent: 96.0, descent: 24.0, cap_height: 70.0)

  # A frame 1000 units tall.
  FRAME = Box.new(x: 0.0, y: 0.0, width: 1000.0, height: 1000.0)

  def test_a_line_box_reaches_from_the_ascent_to_the_descent = assert_equal 120.0, BOLD.line(:title).height

  def test_lines_centered_by_their_capitals_center_from_the_first_capitals_top_to_the_last_baseline
    places = Stack.new(space: FRAME).place([BOLD.caps(:title), BOLD.caps(:subtitle, gap: 60.0)])

    assert_equal [470.0, 600.0], [places[:title].bottom, places[:subtitle].bottom]
    assert_equal 500.0, (places[:title].y + places[:subtitle].bottom) / 2
  end

  def test_lines_centered_by_their_line_boxes_center_from_the_first_ascent_to_the_last_descent
    places = Stack.new(space: FRAME).place([BOLD.line(:title), BOLD.line(:subtitle, gap: 10.0)])

    assert_equal [471.0, 601.0], [BOLD.baseline(places[:title]), BOLD.baseline(places[:subtitle])]
  end

  def test_a_line_is_as_wide_as_it_is_measured = assert_equal [300.0, 300.0], [BOLD.caps(:title, width: 300.0).width, BOLD.line(:title, width: 300.0).width]

  def test_the_type_of_a_font_is_its_ascent_descent_and_cap_height = assert_equal Type.new(ascent: 75.0, descent: 25.0, cap_height: 62.5), Type.of(Fonts::Sans.new(100.0))

  def test_the_type_around_others_reaches_as_far_as_all_of_them = assert_equal Type.new(ascent: 96.0, descent: 30.0, cap_height: 70.0), Type.around([BOLD, Type.new(ascent: 80.0, descent: 30.0, cap_height: 60.0)])

  def test_a_line_box_and_its_capitals_reach_up_from_the_baseline = assert_equal [Box.new(x: 10.0, y: 404.0, width: 300.0, height: 120.0), Box.new(x: 10.0, y: 430.0, width: 300.0, height: 70.0)], [BOLD.line_box(Span.new(10.0, 300.0), 500.0), BOLD.caps_box(Span.new(10.0, 300.0), 500.0)]

  def test_the_middle_of_a_line_box_is_between_its_ascent_and_its_descent = assert_equal 464.0, BOLD.middle(500.0)
end
