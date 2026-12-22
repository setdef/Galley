# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class SpanTest < Minitest::Test
  Span = Galley::Span

  ROW = Span.new(10.0, 100.0)

  def test_has_a_finish_and_a_middle = assert_equal [110.0, 60.0], [ROW.finish, ROW.middle]

  def test_runs_between_two_points_or_is_empty = assert_equal [Span.new(2.0, 3.0), Span.new(5.0, 0.0)], [Span.between(2.0, 5.0), Span.between(5.0, 2.0)]

  def test_reaches_before_and_after_a_point = assert_equal Span.new(425.0, 100.0), Span.about(500.0, 75.0, 25.0)

  def test_the_span_around_others_holds_them_all = assert_equal Span.new(0.0, 120.0), Span.around([ROW, Span.new(0.0, 5.0), Span.new(100.0, 20.0)])

  def test_moves_its_middle_onto_a_point = assert_equal Span.new(-50.0, 100.0), ROW.centered_on(0.0)

  def test_cuts_its_ends_in_never_out = assert_equal [Span.new(20.0, 70.0), ROW], [ROW.cut(20.0, 90.0), ROW.cut(0.0, 200.0)]

  def test_shrinks_or_grows_at_both_ends = assert_equal [Span.new(15.0, 90.0), Span.new(5.0, 110.0)], [ROW.inset(5.0), ROW.inset(-5.0)]
end
