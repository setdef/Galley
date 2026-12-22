# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "galley"

# A card game's layout, written on the gem, gives the places the game's own
# code gave (cards.json), to the last bit. The game's code was run without
# its graphics engine, at every count its callers pass: where a hand of 1
# to 24 cards is held, where 1 to 10 trumps lie on the table, where a deck
# of 1 to 78 cards spreads in its arc, where a peek at 16 trumps goes, where
# a row of 1 to 30 cards to choose among and a grid of a whole pile put each
# card, and where the row of promises puts its diamonds and separators; and
# how kinsoku breaks every Japanese card text, and how the terminal wraps
# every English and Japanese card text to a card's width. The card text is
# the game's own, so the fixture holds it with each character replaced by
# one of the same kind: a wide character by 字, any other by x, whitespace
# and punctuation as they were. The game's code breaks that text where it
# broke the real text, since breaking reads nothing else.
class CardsProofTest < Minitest::Test
  include Galley

  RECORDED = JSON.parse(File.read(File.join(__dir__, "cards.json")))
  HAND_RADIUS = 3600.0

  # The hand's spread gives each card's offset from the hand's middle, from
  # which the game bends the hand along its circle.
  def test_every_hand = RECORDED.fetch("hands").each do |count, places|
    offsets = Spread.new(middle: 0.0, step: 150.0, widest: 1300.0).centers((0...count).to_a).values

    assert_equal places, offsets.map { [800 + it, 880 + (it * it / (2 * HAND_RADIUS)), it / HAND_RADIUS] }, "#{count} cards"
  end

  def test_every_table_of_trumps = RECORDED.fetch("tables").each do |count, xs|
    assert_equal xs, Spread.new(middle: 800, step: 96).centers((0...count).to_a).values
  end

  # The deck's arc: each card's angle from straight up, in one arc, or in
  # two past 64 cards; the game puts each on its circle.
  def test_every_arc_of_the_deck = RECORDED.fetch("arcs").each do |count, angles|
    rows = (count > 64) ? 2 : 1
    per = (count / rows.to_f).ceil
    arc = Spread.new(middle: 0.0, step: 0.94 / 55, widest: 0.94)

    assert_equal angles, (0...rows).flat_map { |row| arc.centers((0...([per, count - (row * per)].min)).to_a).values }, "#{count} cards"
  end

  # Four to a row, upward from above the trumps' stack.
  def test_the_peek_at_the_trumps
    grid = Grid.of(Box.new(x: 106, y: 556, width: 92, height: -150), columns: 4)

    assert_equal RECORDED.fetch("peeks"), grid.place((0...16).to_a).boxes.values.map { [it.x, it.y] }
  end

  def test_every_row_of_cards_to_choose_among = RECORDED.fetch("rows of cards").each do |count, scale, gap, xs|
    assert_equal xs, Spread.new(middle: 930, step: (200 * scale) + gap, widest: 1180).from_first((0...count).to_a).values, "#{count} cards"
  end

  # A row for each suit there is, each spread about the middle.
  def test_every_grid_of_a_pile = RECORDED.fetch("grids of cards").each do |counts, places|
    rows = Grid.of(Box.new(x: 0, y: 292, width: 0, height: 100), columns: 1)
    got = counts.reject(&:zero?).each_with_index.flat_map do |count, row|
      Spread.new(middle: 900, step: 62, widest: 1040).from_first((0...count).to_a).values.map { [it, rows.box(0, row).y] }
    end

    assert_equal places, got
  end

  # Diamonds 16 apart, soonest first, with 14 more before each turn after
  # the first; a separator stands in that room.
  def test_every_row_of_promises = RECORDED.fetch("promise rows").each do |counts, slots, separators|
    widths = counts.each_with_index.flat_map { |count, ahead| [*([[[:gap, ahead], 14]] if ahead.positive?), *Array.new(count) { [[ahead, it], 16] }] }.to_h
    places = Row.new(space: Box.new(x: 100, y: 296, width: 0, height: 0), align: :start).place(widths)
    gaps, diamonds = places.boxes.partition { |name, _| name.first == :gap }.map(&:to_h)

    assert_equal [slots, separators], [diamonds.values.map(&:x), gaps.values.map { it.x + (14 / 2.0) - (16 / 2.0) }]
  end

  def test_every_japanese_card_text_by_kinsoku = RECORDED.fetch("kinsoku").each do |text, characters, lines|
    assert_equal lines, Kinsoku.lines(text) { it.scan(/.{1,#{characters}}/m) }, text
  end

  # The terminal counts a wide character as two columns.
  def test_every_card_text_wrapped_to_a_terminal = RECORDED.fetch("terminal wraps").each do |text, columns, lines|
    wrap = Wrap.within(columns) { it.each_char.sum { |char| char.match?(/[\p{Han}\p{Hiragana}\p{Katakana}、。「」（）ー]/) ? 2 : 1 } }

    assert_equal lines, wrap.broken(text), text
  end
end
