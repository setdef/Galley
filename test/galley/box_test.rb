# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class BoxTest < Minitest::Test
  Box = Galley::Box
  Span = Galley::Span

  CARD = Box.new(x: 10.0, y: 20.0, width: 100.0, height: 40.0)

  def test_has_edges_and_a_middle = assert_equal [110.0, 60.0, 60.0, 40.0], [CARD.right, CARD.bottom, CARD.center_x, CARD.center_y]

  def test_is_a_span_across_and_a_span_down = assert_equal CARD, Box.of(CARD.across, CARD.down)

  def test_cuts_its_left_and_right_edges_in = assert_equal Box.new(x: 30.0, y: 20.0, width: 80.0, height: 40.0), CARD.cut_across(30.0, 200.0)

  def test_cuts_its_top_and_bottom_edges_in = assert_equal Box.new(x: 10.0, y: 20.0, width: 100.0, height: 10.0), CARD.cut_down(0.0, 30.0)

  def test_a_box_cut_to_nothing_is_empty = assert_equal [0.0, 0.0], [CARD.cut_across(200.0, 300.0).width, CARD.cut_down(0.0, 0.0).height]

  def test_shrinks_or_grows_on_every_side = assert_equal [Box.new(x: 15.0, y: 25.0, width: 90.0, height: 30.0), Box.new(x: 5.0, y: 15.0, width: 110.0, height: 50.0)], [CARD.inset(5.0), CARD.inset(-5.0)]

  def test_the_box_around_others_holds_them_all = assert_equal Box.new(x: 10.0, y: 0.0, width: 110.0, height: 60.0), Box.around([CARD, Box.new(x: 100.0, y: 0.0, width: 20.0, height: 5.0)])
end
