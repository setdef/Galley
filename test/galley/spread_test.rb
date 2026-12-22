# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"

class SpreadTest < Minitest::Test
  include Galley

  # A hand of cards held about 800, their middles 150 apart, the first and
  # last no more than 1200 apart.
  HAND = Spread.new(middle: 800.0, step: 150.0, widest: 1200.0)

  def test_things_spread_a_step_apart_about_the_middle = assert_equal({ a: 650.0, b: 800.0, c: 950.0 }, HAND.centers(%i[a b c]))

  def test_too_many_come_closer_together_to_stay_within_the_widest
    hand = HAND.centers((0...13).to_a)

    assert_equal [200.0, 300.0, 1400.0], [hand[0], hand[1], hand[12]]
  end

  def test_one_thing_is_at_the_middle = assert_equal({ a: 800.0 }, HAND.centers(%i[a]))

  def test_the_step_narrows_only_for_two_or_more = assert_equal [150.0, 150.0, 100.0], [HAND.step_for(1), HAND.step_for(9), HAND.step_for(13)]

  def test_from_the_first_the_steps_count_from_the_first_thing = assert_equal({ a: 650.0, b: 800.0, c: 950.0 }, HAND.from_first(%i[a b c]))

  def test_without_a_widest_the_step_never_narrows = assert_equal 96.0, Spread.new(middle: 0.0, step: 96.0).step_for(100)
end
