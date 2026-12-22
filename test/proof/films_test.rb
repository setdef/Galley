# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "galley"

# Three short films' layout, written on the gem, gives the places the
# films' code gave (films.json). Their Ruby versions were drawn at every
# tenth of a second, and each call at a seam where they place things was
# recorded: each stack of lines centered by their capitals or hung from a
# top, each column and row of monospaced text, each grid centered by its
# columns, each run of letters started at a left edge, and each line of
# type centered on its baseline. Their first versions, in Node, were drawn
# at moments in each scene, and each line they set across was recorded,
# with the widths they measured: captions in parts laid end to end and
# centered, monospaced text by its columns, and a terminal's prompt
# centered by its columns.
class FilmsProofTest < Minitest::Test
  include Galley

  RECORDED = JSON.parse(File.read(File.join(__dir__, "films.json")))
  RUBY = RECORDED.fetch("ruby")
  NODE = RECORDED.fetch("node")

  # A frame 1920 by 1080; a stack with a top hangs from it.
  FRAME = Box.new(x: 0, y: 0, width: 1920, height: 1080)

  # The films draw on whole pixels, so they round each baseline.
  def test_every_stack_of_lines = RUBY.fetch("stacks").each do |call|
    top = call.fetch("top")
    lines = call.fetch("caps").zip([0, *call.fetch("gaps")]).each_with_index.map { |(cap, gap), index| Type.new(ascent: 0.0, descent: 0.0, cap_height: cap).caps(index, gap:) }
    places = Stack.new(space: top ? FRAME.with(y: top) : FRAME, align: top ? :start : :center).place(lines)

    assert_equal call.fetch("baselines"), places.boxes.values.map { it.bottom.round }, call.inspect
  end

  def test_every_column_of_monospaced_text = RUBY.fetch("columns").each do |cell, left, column, x|
    assert_equal x, Grid.of(Box.new(x: left, y: 0, width: cell, height: 0), columns: 1).box(column, 0).x
  end

  def test_every_row_of_monospaced_text = RUBY.fetch("rows").each do |baseline, line_height, row, placed|
    assert_equal placed, Grid.of(Box.new(x: 0, y: baseline, width: 0, height: line_height), columns: 1).box(0, row).y
  end

  def test_every_grid_centered_by_its_columns = RUBY.fetch("centered grids").each do |cell, columns, x|
    assert_equal x, Grid.of(Box.new(x: 0.0, y: 0.0, width: cell, height: 0.0), columns:).centered_on(960).box(0, 0).x
  end

  # Letters drawn centered on a point, from a run's left edge: the middle
  # of a run of cells, so many cells wide.
  def test_every_run_started_at_a_left_edge = RUBY.fetch("starts").each do |left, count, cell, middle|
    assert_equal middle, Box.new(x: left, y: 0, width: count * cell, height: 0).center_x
  end

  def test_every_line_centered_on_its_baseline = RUBY.fetch("middles").each do |ascent, descent, baseline|
    assert_equal baseline - ((ascent - descent) / 2.0), Type.new(ascent:, descent:, cap_height: 0.0).middle(baseline)
  end

  def test_every_caption_set_across_in_node = NODE.fetch("captions").each do |widths, xs|
    places = Row.new(space: FRAME).place(widths.each_with_index.to_h { |width, index| [index, width] })

    assert_equal xs, places.boxes.values.map(&:x)
  end

  def test_every_column_of_monospaced_text_in_node = NODE.fetch("columns").each do |left, cell, column, x|
    assert_equal x, Grid.of(Box.new(x: left, y: 0, width: cell, height: 0), columns: 1).box(column, 0).x
  end

  def test_every_line_of_code_centered_in_node = NODE.fetch("centered").each do |cell, count, places|
    grid = Grid.of(Box.new(x: 0.0, y: 0.0, width: cell, height: 0.0), columns: count).centered_on(960)

    places.each { |column, x| assert_equal x, grid.box(column, 0).x }
  end

  def test_the_terminal_prompt_in_node
    cell, columns, middle, xs = NODE.fetch("terminal")
    grid = Grid.of(Box.new(x: 0.0, y: 0.0, width: cell, height: 0.0), columns:).centered_on(middle)

    assert_equal xs, [grid.box(0, 0).x, grid.box(2, 0).x]
  end
end
