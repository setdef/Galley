# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class LineTest < Minitest::Test
  include Galley

  # "Game over" in a sans at 100: 450 wide, its lines reaching 75 above the
  # baseline and 25 below, its capitals 62.5 tall.
  TITLE = Line.of(Fonts::Sans.new(100.0), "Game over")

  # "Score " in a sans at 40, 120 wide, and "42" at 80, 80 wide.
  SCORE = Line.new(texts: { label: Text.new(Fonts::Sans.new(40.0), "Score "), points: Text.new(Fonts::Sans.new(80.0), "42") })

  def test_a_line_is_as_wide_as_its_font_measures_its_text = assert_equal 450.0, TITLE.width

  def test_a_line_measures_each_text_and_its_font_s_characters_once_when_it_is_set
    font = Fonts::Counting.new([])
    Line.of(font, "Game over")

    assert_equal ["Game over", "0"], font.measured
  end

  def test_placing_a_line_again_or_asking_for_its_columns_again_measures_nothing_more
    font = Fonts::Counting.new([])
    line = Line.of(font, "Game over")
    measured = font.measured.dup
    placed = line.at(100.0, baseline: 0.0, align: :finish)
    [placed.box, placed.caps, placed[:text], placed.column(2), placed.column(9), placed.at(0.0).column(4)]

    assert_equal measured, font.measured
  end

  def test_a_line_box_reaches_from_the_ascent_above_the_baseline_to_the_descent_below = assert_equal Box.new(x: 100.0, y: 425.0, width: 450.0, height: 100.0), TITLE.at(100.0, baseline: 500.0).box

  def test_the_capitals_stand_from_their_top_to_the_baseline = assert_equal Box.new(x: 100.0, y: 437.5, width: 450.0, height: 62.5), TITLE.at(100.0, baseline: 500.0).caps

  def test_a_line_starts_at_a_point_is_centered_on_it_or_ends_at_it = assert_equal [960.0, 735.0, 510.0], %i[start middle finish].map { TITLE.at(960.0, baseline: 0.0, align: it).left }

  def test_across_a_space_a_line_starts_at_its_start_is_centered_in_it_or_ends_at_its_finish = assert_equal [100.0, 375.0, 650.0], %i[start middle finish].map { TITLE.across(Span.new(100.0, 1000.0), baseline: 0.0, align: it).left }

  def test_a_line_too_wide_to_center_in_its_space_starts_at_its_start_when_centered_only_if_it_fits = assert_equal [100.0, 375.0], [400.0, 1000.0].map { TITLE.across(Span.new(100.0, it), baseline: 0.0, align: :center).left }

  def test_a_line_moved_across_stays_on_its_baseline = assert_equal [300.0, 500.0], TITLE.at(0.0, baseline: 500.0).at(300.0).then { [it.left, it.baseline] }

  def test_a_line_fits_a_room_at_least_as_wide_as_it = assert_equal [true, false], [TITLE.fits?(450.0), TITLE.fits?(449.0)]

  def test_texts_in_different_fonts_stand_side_by_side_on_one_baseline
    score = SCORE.at(100.0, baseline: 500.0)

    assert_equal Box.new(x: 100.0, y: 470.0, width: 120.0, height: 40.0), score[:label]
    assert_equal Box.new(x: 220.0, y: 440.0, width: 80.0, height: 80.0), score[:points]
  end

  def test_the_boxes_of_a_line_of_several_fonts_reach_as_far_as_the_tallest
    score = SCORE.at(100.0, baseline: 500.0)

    assert_equal [Box.new(x: 100.0, y: 440.0, width: 200.0, height: 80.0), Box.new(x: 100.0, y: 450.0, width: 200.0, height: 50.0)], [score.box, score.caps]
  end

  def test_a_monospaced_line_has_columns_one_character_wide_and_as_tall_as_its_line_box
    code = Line.of(Fonts::Sans.new(20.0), "rake test").at(100.0, baseline: 50.0)

    assert_equal [Box.new(x: 130.0, y: 35.0, width: 10.0, height: 20.0), 220.0], [code.column(3), code.column(12).x]
  end

  def test_a_room_holds_as_many_columns_as_a_line_of_that_many_characters_fits
    code = Line.of(Fonts::Sans.new(20.0), "rake test")

    assert_equal [0, 0, 9, 10, 10, 19], [-5.0, 9.0, 99.9, 100.0, 109.9, 195.0].map { code.columns_within(it) }
  end

  # A column 0.1 wide: 17 of them are 1.7000000000000002 wide, a bit more than
  # 1.7, and 43 are 4.3 wide, though 4.3 divided by 0.1 comes to just under 43.
  def test_a_room_holds_the_columns_whose_widths_add_up_to_no_more_than_it
    tenths = Fonts::Measured.new(1.0, 0.0, 1.0, 0.1)
    fits_4_3 = -> (count) { Line.of(tenths, "x" * count).fits?(4.3) }

    assert_equal [16, 43, 80], [1.7, 4.3, 8.0].map { Line.of(tenths, "").columns_within(it) }
    assert_equal [true, false], [fits_4_3.call(43), fits_4_3.call(44)]
  end

  def test_a_terminal_holds_a_column_for_each_of_its_columns_of_room = assert_equal 80, Line.of(Fonts::Terminal.new, "").columns_within(80.0)

  def test_a_line_of_several_fonts_holds_columns_of_its_first_font = assert_equal 12, SCORE.columns_within(240.0)

  def test_asking_how_many_columns_fit_measures_nothing_more
    font = Fonts::Counting.new([])
    line = Line.of(font, "$ ")
    measured = font.measured.dup
    line.columns_within(100.0)

    assert_equal measured, font.measured
  end

  def test_a_terminal_counts_columns_from_the_line_start = assert_equal 4.0, Line.of(Fonts::Terminal.new, "$ ls").at(2.0, baseline: 1.0).column(2).x

  def test_a_terminal_measures_a_line_in_columns_and_rows = assert_equal Box.new(x: 2.0, y: 4.0, width: 8.0, height: 1.0), Line.of(Fonts::Terminal.new, "カード 1").at(2.0, baseline: 5.0).box
end
