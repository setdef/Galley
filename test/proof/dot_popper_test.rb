# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "galley"

# Dot Popper's layout, written on the gem, gives the places Dot Popper's own
# code gave (dot_popper.json), to the last bit. Dot Popper's screens were
# laid out at each window size its own tests step through, from phones to
# big screens, each with its safe area the whole window and with a phone's
# notch cut out, measuring with the type sizes its windowless measure gives.
# Each call at a seam where it places things was recorded with what it was
# given and what it gave: its Column's stacks, kept as a digest of their
# places; its lines broken to a width, with every width it measured; its
# headings and its name shrunk and grown; its rows, grids, and keypads;
# its credits' lines; and its Stats cards.
class DotPopperProofTest < Minitest::Test
  include Galley

  RECORDED = JSON.parse(File.read(File.join(__dir__, "dot_popper.json")))
  ALIGN = { "center" => :center, "top" => :start }.freeze

  def test_every_column_of_blocks = RECORDED.fetch("stacks").each do |call|
    by_scale = call.fetch("blocks")
    stack = Stack.new(space: box(call.fetch("room")), align: ALIGN.fetch(call.fetch("align")))
    places = stack.fit(call.fetch("scales")) { |scale| by_scale.fetch(scale.to_s).map { |name, height, gap, width, drop| Block.new(name:, height:, gap:, width:, drop:) } }

    assert_equal call.fetch("digest"), digest(places), call.fetch("room").inspect
  end

  def test_every_line_filled_balanced_broken_and_hanging = RECORDED.fetch("lines").each do |kind, calls|
    calls.each do |text, room, widths, lines|
      wrap = Wrap.within(room) { widths.fetch(it) }

      assert_equal lines, wrap.public_send({ "filled" => :lines, "balanced" => :balanced, "broken" => :broken, "hanging" => :hanging }.fetch(kind), text), "#{kind} #{text}"
    end
  end

  # Layout#heading_place: centered and shrunk to fit; on a short window, in
  # the room either side of Back, or else in the room right of it.
  def test_every_heading = RECORDED.fetch("headings").each do |call|
    widths = call.fetch("widths").to_h
    fit = -> (room, least) { Shrink.new(from: call.fetch("heading"), least:).fitting { widths.fetch(it) <= room } }
    safe = box(call.fetch("safe"))
    margin = call.fetch("margin")
    center = call.fetch("center")
    back = box(call.fetch("back")).right

    assert_equal call.fetch("placed"), heading(call, fit, safe, margin, center, back), call.fetch("text")
  end

  # HomeLayout#name_size: shrunk to the room, then grown while the next size
  # still fits it and the window's height.
  def test_every_size_of_the_games_name = RECORDED.fetch("name sizes").each do |call|
    widths = call.fetch("widths").to_h
    heights = call.fetch("heights").to_h
    room = call.fetch("width") * 0.96
    shrunk = Shrink.new(from: call.fetch("from"), least: 22).size { widths.fetch(it) <= room }
    grown = Grow.new(from: shrunk, most: 200).size { widths.fetch(it) < room && heights.fetch(it) < call.fetch("safe height") * 0.28 }

    assert_equal call.fetch("size"), grown
  end

  # HomeLayout#pill_row: centered on a point, squeezed by Home's own share
  # where the safe area is short of room.
  def test_every_row_of_pills = RECORDED.fetch("pill rows").each do |call|
    widths = squeezed_pills(call, call.fetch("widths").each_with_index.to_h { |width, index| [index, width] })
    row = Row.new(space: Box.new(x: call.fetch("center"), y: call.fetch("y"), width: 0.0, height: call.fetch("height")), gap: 10.0)

    assert_equal call.fetch("placed"), rects(row.place(widths))
  end

  # GameOverLayout#buttons: Home and Share my score squeezed into their row.
  # Game Over adds the gap to Home's right edge, where a Row adds Home's
  # width and the gap together, so the gap is a thing in the row of its own.
  def test_every_row_of_game_overs_buttons = RECORDED.fetch("squeezed rows").each do |call|
    space = box(call.fetch("row"))
    home, share = call.fetch("widths")
    squeezed = Row.new(space:, gap: call.fetch("gap")).squeezed({ home:, share: })
    places = Row.new(space:, align: :start).place({ home: squeezed.fetch(:home), gap: call.fetch("gap"), share: squeezed.fetch(:share) })

    assert_equal call.fetch("placed"), [places[:home], places[:share]].map { rect(it) }
  end

  # ShareLayout#buttons: Close and Copy either side of the row's middle. The
  # share preview subtracts a button's width and then half the gap from the
  # middle; a Row centered on the middle subtracts half of both buttons and
  # the gap at once, which rounds otherwise in the last bit for some widths.
  def test_close_and_copy_either_side_of_the_middle = RECORDED.fetch("button pairs").each do |call|
    space = box(call.fetch("row"))
    width = [(space.width - call.fetch("apart")) / 2.0, call.fetch("most")].min
    places = Row.new(space:, gap: call.fetch("apart")).place({ close: width, copy: width })

    call.fetch("placed").zip([places[:close], places[:copy]]).each do |placed, box|
      assert_in_delta placed[0], box.x, 2 * Float::EPSILON * placed[0].abs
      assert_equal placed[1..], rect(box)[1..]
    end
  end

  def test_every_set_of_homes_large_buttons = RECORDED.fetch("tiles").each do |call|
    names = call.fetch("rows").each_with_index.flat_map { |count, row| Array.new(count) { [row, it] } }
    grid = Grid.of(Box.new(x: call.fetch("left"), y: call.fetch("top"), width: call.fetch("width"), height: call.fetch("height")), columns: [*call.fetch("rows"), 1].max, gap: call.fetch("gap"))

    assert_equal call.fetch("placed"), rects(grid.place(names))
  end

  # CodePad: three keys across and four down filling the pad, each no
  # taller than a key may be.
  def test_every_keypad = RECORDED.fetch("code pads").each do |call|
    key = Grid.of(box(call.fetch("rect")), columns: 3, gap: call.fetch("gap")).divided(rows: 4).box(0, 0)
    keys = Grid.of(key.with(height: [call.fetch("key height"), key.height].min), columns: 3, gap: call.fetch("gap"))

    assert_equal call.fetch("placed"), rects(keys.place((0...12).to_a))
  end

  def test_every_row_of_equal_buttons = RECORDED.fetch("rows of").each do |call|
    count = call.fetch("count")
    grid = Grid.of(Box.new(x: call.fetch("left"), y: call.fetch("y"), width: call.fetch("width"), height: call.fetch("height")), columns: count, gap: call.fetch("gap")).divided

    assert_equal call.fetch("placed"), rects(grid.place((0...count).to_a))
  end

  def test_every_settings_choices = RECORDED.fetch("settings").each do |call|
    count = call.fetch("count")

    assert_equal call.fetch("placed"), rects(Grid.of(box(call.fetch("frame")), columns: count).divided.place((0...count).to_a))
  end

  # ThemesLayout#cards: as few rows as give each card room for its name,
  # each row centered, a little above the room's middle; or two to a row,
  # the first alone across the room when the count is odd.
  def test_every_set_of_theme_cards = RECORDED.fetch("theme grids").each do |call|
    assert_equal call.fetch("placed"), theme_cards(call)
  end

  # AchievementsLayout#cells: a short last row centered, each row spread
  # about the middle, the grid centered down its window and scrolled.
  def test_every_grid_of_achievements = RECORDED.fetch("achievement grids").each do |call|
    assert_equal call.fetch("placed"), achievements(call)
  end

  # CreditsLines.set: every line of every block one under another, a block
  # some lines below the one before, a paragraph six tenths of a line.
  def test_the_credits_lines = RECORDED.fetch("credits").each do |call|
    places = Stack.new(space: Box.new(x: 0.0, y: 0.0, width: 0.0, height: 0.0), align: :start).place(credit_lines(call))

    assert_equal call.fetch("ys"), places.boxes.values.map(&:center_y)
    assert_equal call.fetch("height"), places.boxes.values.last.bottom
  end

  # StatsLayout#cards: one to three columns centered across the window, the
  # cards of each one under another from the list's top. A card takes its
  # column's left edge from the grid, and its top from the column's stack.
  def test_every_set_of_stats_cards = RECORDED.fetch("stats").each do |call|
    assert_equal call.fetch("placed"), stats_cards(call)
  end

  private def heading(call, fit, safe, margin, center, back)
    return [fit.(safe.width - (2 * margin), 18) || 18, center] unless call.fetch("short")

    centered = fit.(2.0 * (center - back - margin), 24)
    return [centered, center] if centered

    left = back + margin
    right = safe.right - margin
    [fit.(right - left, 14) || 14, (left + right) / 2.0]
  end

  private def squeezed_pills(call, widths)
    safe = box(call.fetch("safe"))
    most = (2 * (safe.width - call.fetch("margin") - (call.fetch("center") - safe.x)).clamp(0.0, safe.width)) - 10.0
    total = widths.values.sum + ((widths.size - 1) * 10.0)
    (total > most) ? widths.transform_values { it * most / total } : widths
  end

  private def theme_cards(call)
    room = box(call.fetch("room"))
    gap = call.fetch("gap")
    count = call.fetch("count")
    rows = (1..3).find { theme_rows_fit?(call, room, gap, it) }
    rows ? theme_rows(call, room, gap, (count / rows.to_f).ceil) : theme_pairs(call, room, gap)
  end

  private def theme_width(call, room, gap, per) = [(room.width - ((per - 1) * gap)) / per, call.fetch("widest")].min

  private def theme_rows_fit?(call, room, gap, rows)
    width = theme_width(call, room, gap, (call.fetch("count") / rows.to_f).ceil)
    width >= 150.0 && (rows * width * call.fetch("ratio")) + ((rows - 1) * gap) <= room.height
  end

  private def theme_rows(call, room, gap, per)
    width = theme_width(call, room, gap, per)
    height = width * call.fetch("ratio")
    count = call.fetch("count")
    slices = (count / per.to_f).ceil
    top = room.y + [(room.height - ((slices * height) + ((slices - 1) * gap))) / 3.0, 0.0].max
    rects(Grid.of(Box.new(x: 0.0, y: top, width:, height:), columns: per, gap:).centered((0...count).to_a, on: call.fetch("center")))
  end

  private def theme_pairs(call, room, gap)
    count = call.fetch("count")
    width = (room.width - gap) / 2.0
    rows = (count / 2.0).ceil
    height = [width * call.fetch("ratio") * 0.9, (room.height - ((rows - 1) * gap)) / rows].min
    grid = Grid.of(Box.new(x: room.x, y: room.y, width:, height:), columns: 2, gap:)
    slices = count.odd? ? [[0], *(1...count).each_slice(2)] : (0...count).each_slice(2).to_a
    slices.each_with_index.flat_map { |slice, row| (slice.size == 1) ? [rect(grid.box(0, row).with(width: room.width))] : slice.each_index.map { rect(grid.box(it, row)) } }
  end

  private def achievements(call)
    window = box(call.fetch("window"))
    radius = call.fetch("radius")
    short = call.fetch("short")
    count = call.fetch("count")
    columns = (window.width / (radius * 3.0)).floor.clamp(2, count)
    rows = (0...count).each_slice(columns).to_a
    cell = (radius * 2) + (short ? 28.0 : 36.0)
    pitch = cell + (short ? 10.0 : 18.0)
    top = Stack.new(space: window).place([Block.new(name: :grid, height: (rows.size * pitch) - (pitch - cell))])[:grid].y - call.fetch("offset")
    down = Grid.of(Box.new(x: 0.0, y: top, width: 0.0, height: cell), columns: 1, gap: pitch - cell)
    spread = Spread.new(middle: call.fetch("center"), step: [window.width / columns, radius * 3.4].min)
    rows.each_with_index.flat_map do |row, index|
      y = down.box(0, index).y + radius
      spread.centers(row).values.map { [it, y, y + radius + (short ? 16.0 : 20.0)] }
    end
  end

  private def credit_lines(call)
    step = call.fetch("size") * call.fetch("line")
    apart = { "heading" => 1.8, "subheading" => 1.2, "note" => 0.9, "legal" => 0.9 }
    call.fetch("broken").each_with_index.flat_map do |paragraphs, block|
      paragraphs.each_with_index.flat_map do |lines, paragraph|
        lines.each_index.map do |line|
          gap = if line.positive? || (paragraph.zero? && block.zero?) then 0.0
          elsif paragraph.zero? then step * apart.fetch(call.fetch("kinds").fetch(block))
          else step * 0.6
          end
          Block.new(name: [block, paragraph, line], height: step, gap:)
        end
      end
    end
  end

  private def stats_cards(call)
    window = box(call.fetch("window"))
    columns = call.fetch("columns")
    heights = { "chart" => { 1 => 183.0, 2 => 277.0, 3 => 180.0 }.fetch(columns), "records" => 28.0 + (33.0 * 4) + 8, "goal" => (columns == 3) ? 96.0 : 84.0, "totals" => 28.0 + (28.0 * 5) + 8 }
    groups = { 1 => [%w[chart records goal totals]], 2 => [%w[chart goal], %w[records totals]], 3 => [%w[chart], %w[records], %w[goal totals]] }.fetch(columns)
    width = [(window.width - ((columns - 1) * 12.0)) / columns, (columns == 2) ? 552.0 : Float::INFINITY].min
    grid = Grid.of(Box.new(x: 0.0, y: 0.0, width:, height: 0.0), columns:, gap: 12.0).centered_on(window.center_x)
    groups.each_with_index.flat_map do |kinds, column|
      column_box = grid.box(column, 0)
      stacked = Stack.new(space: column_box, align: :start).place(kinds.map { Block.new(name: it, height: heights.fetch(it), gap: 12.0, width:) })
      kinds.map { rect(column_box.with(y: stacked[it].y, height: stacked[it].height)) }
    end
  end

  private def box((x, y, width, height)) = Box.new(x:, y:, width:, height:)

  private def rect(box) = [box.x, box.y, box.width, box.height]

  private def rects(places) = places.boxes.values.map { rect(it) }

  private def digest(places) = Digest::SHA256.hexdigest([places.scale, places.fits?, *places.boxes.map { |name, box| [name, *rect(box).map { bits(it) }].join(" ") }].join("\n"))

  private def bits(value) = [value.to_f].pack("G").unpack1("H*")
end
