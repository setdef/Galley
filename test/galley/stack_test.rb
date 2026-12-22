# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

class StackTest < Minitest::Test
  include Galley

  ROOM = Box.new(x: 0.0, y: 100.0, width: 200.0, height: 300.0)

  # A game's last screen: the score must stay, the hint and the summary may
  # go, the hint first.
  RESULT = lambda do |scale|
    [
      Block.new(name: :score, height: 200 * scale),
      Block.new(name: :hint, height: 100 * scale, drop: 1),
      Block.new(name: :summary, height: 100 * scale, drop: 2),
      Block.new(name: :prompt, height: 50 * scale),
    ]
  end

  def test_blocks_go_one_under_another_as_a_group_centered_down_the_space_each_its_gap_below_the_last
    placed = Stack.new(space: ROOM).place([Block.new(name: :a, height: 40.0, gap: 99.0, width: 80.0), Block.new(name: :b, height: 60.0, gap: 20.0, width: 120.0)])

    assert_equal [Box.new(x: 60.0, y: 190.0, width: 80.0, height: 40.0), Box.new(x: 40.0, y: 250.0, width: 120.0, height: 60.0)], [placed[:a], placed[:b]]
    assert placed.fits?
  end

  def test_a_stack_can_start_at_the_top_of_its_space = assert_equal 100.0, Stack.new(space: ROOM, align: :start).place([Block.new(name: :a, height: 40.0)])[:a].y

  def test_a_group_too_tall_starts_at_the_top_and_runs_past_the_bottom
    placed = Stack.new(space: ROOM).place([Block.new(name: :a, height: 400.0)])

    assert_equal 100.0, placed[:a].y
    refute placed.fits?
  end

  def test_places_are_asked_for_by_name = refute Stack.new(space: ROOM).place([Block.new(name: :a, height: 1.0)]).key?(:b)

  def test_the_bounds_hold_every_place_and_there_are_none_without_places
    placed = Stack.new(space: ROOM).place([Block.new(name: :a, height: 40.0, width: 80.0), Block.new(name: :b, height: 60.0, gap: 20.0, width: 120.0)])

    assert_equal Box.new(x: 40.0, y: 190.0, width: 120.0, height: 120.0), placed.bounds
    assert_nil Stack.new(space: ROOM).place([]).bounds
  end

  def test_type_shrinks_to_the_largest_scale_that_fits
    placed = Stack.new(space: ROOM).fit([1.0, 0.9, 0.8, 0.7]) { |scale| [Block.new(name: :a, height: 360 * scale)] }

    assert_equal [0.8, true], [placed.scale, placed.key?(:a)]
  end

  def test_short_of_room_at_the_smallest_scale_the_least_needed_blocks_go_and_the_type_grows_back
    placed = Stack.new(space: ROOM).fit([1.0, 0.9, 0.8, 0.7], &RESULT)

    assert_equal [false, true, true, true], %i[hint summary score prompt].map { placed.key?(it) }
    assert_equal [0.8, true], [placed.scale, placed.fits?]
  end

  def test_blocks_that_must_stay_stay_even_when_nothing_fits
    placed = Stack.new(space: ROOM).fit([1.0]) { [Block.new(name: :score, height: 400.0), Block.new(name: :hint, height: 10.0, drop: 1)] }

    assert_equal [true, false, false, 100.0], [placed.key?(:score), placed.key?(:hint), placed.fits?, placed[:score].y]
  end

  # A title and a tagline in a bold whose lines reach 96 above the
  # baseline and 24 below, its capitals 70 tall, each character 10 wide.
  BOLD = Fonts::Measured.new(96.0, 24.0, 70.0, 10.0)
  CARD = { title: Line.of(BOLD, "Game over"), tagline: Line.of(BOLD, "Play again?") }.freeze

  def test_lines_stacked_by_their_capitals_center_from_the_first_capitals_top_to_the_last_baseline
    card = Stack.new(space: Box.new(x: 0.0, y: 0.0, width: 1000.0, height: 1000.0)).lines(CARD, by: :caps, gap: 60.0)

    assert_equal [[455.0, 470.0], [445.0, 600.0]], card.values.map { [it.left, it.baseline] }
  end

  def test_lines_stacked_by_their_line_boxes_center_from_the_first_ascent_to_the_last_descent = assert_equal [471.0, 601.0], Stack.new(space: Box.new(x: 0.0, y: 0.0, width: 1000.0, height: 1000.0)).lines(CARD, by: :box, gap: 10.0).values.map(&:baseline)

  def test_lines_stacked_from_the_top_hang_their_first_capitals_from_it = assert_equal 170.0, Stack.new(space: ROOM, align: :start).lines(CARD, by: :caps)[:title].baseline

  # A title over a row of buttons 200 wide and 50 tall, in a frame 1000
  # units square.
  FRAME = Box.new(x: 0.0, y: 0.0, width: 1000.0, height: 1000.0)

  def buttons(gap) = Block.new(name: :buttons, height: 50.0, gap:, width: 200.0)

  def test_a_line_stands_by_its_capitals_among_blocks_and_its_place_is_the_box_of_its_capitals
    places = Stack.new(space: FRAME).place([CARD[:title].block(:title, by: :caps), buttons(60.0)])
    title = places.lines.fetch(:title)

    assert_equal [455.0, 480.0], [title.left, title.baseline]
    assert_equal [title.caps, Box.new(x: 400.0, y: 540.0, width: 200.0, height: 50.0)], [places[:title], places[:buttons]]
  end

  def test_a_line_stands_by_its_line_box_among_blocks_and_its_place_is_its_line_box
    places = Stack.new(space: FRAME).place([CARD[:title].block(:title, by: :box), buttons(10.0)])
    title = places.lines.fetch(:title)

    assert_equal [506.0, title.box, 540.0], [title.baseline, places[:title], places[:buttons].y]
  end

  def test_only_lines_stand_among_the_places = assert_equal %i[title], Stack.new(space: FRAME).place([CARD[:title].block(:title, by: :caps), buttons(0.0)]).lines.keys

  def test_a_line_shrinks_with_the_scale_its_stack_fits_at
    placed = Stack.new(space: ROOM).fit([2.0, 1.0]) { |scale| [Line.of(Fonts::Sans.new(160.0 * scale), "Over").block(:title, by: :box), buttons(10.0)] }

    assert_equal [1.0, 260.0], [placed.scale, placed.lines.fetch(:title).baseline]
  end

  def test_a_line_always_stays_when_blocks_are_left_out
    placed = Stack.new(space: ROOM).fit([1.0]) { [CARD[:title].block(:title, by: :caps), Block.new(name: :hint, height: 300.0, drop: 1)] }

    assert_equal [true, false], [placed.lines.key?(:title), placed.key?(:hint)]
  end

  def test_two_stacks_side_by_side_keep_the_lines_of_both
    left = Stack.new(space: FRAME).place([CARD[:title].block(:title, by: :caps)])
    right = Stack.new(space: FRAME).place([CARD[:tagline].block(:tagline, by: :caps)])

    assert_equal %i[title tagline], left.merge(right).lines.keys
  end

  def test_two_stacks_placed_side_by_side_are_one_set_of_places
    left = Stack.new(space: ROOM.with(width: 100.0)).place([Block.new(name: :a, height: 10.0)])
    right = Stack.new(space: ROOM.with(x: 100.0, width: 100.0)).place([Block.new(name: :b, height: 400.0)])

    assert_equal [true, true, false], [left.merge(right).key?(:a), left.merge(right).key?(:b), left.merge(right).fits?]
  end
end
