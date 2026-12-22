# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Stack < Data.define(:space, :align)
    SLACK = 1e-6

    def initialize(space:, align: :center) = super

    def place(blocks, scale: 1.0) = placing(blocks, boxes(blocks), scale)

    def fit(scales, &blocks) = Fitting.of(room, scales, blocks).places(self)

    def lines(lines, by:, gap: 0.0) = place(lines.map { |name, line| line.block(name, by:, gap:) }).lines

    private def room = Room.new(space.height)

    private def placing(blocks, boxes, scale) = Places.new(boxes:, scale:, fits: room.holds?(blocks), lines: standing(blocks, boxes))

    private def standing(blocks, boxes) = blocks.map { it.lines(boxes) }.reduce({}, :merge)

    private def boxes(blocks) = placed(blocks, tops(blocks))

    private def placed(blocks, tops) = blocks.each_with_index.to_h { |block, index| block.placed(tops.fetch(index), middle) }

    private def middle = space.center_x

    private def tops(blocks) = Run.of(blocks).starts_in(space.down, align)
  end
end
