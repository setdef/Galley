# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Box < Data.define(:x, :y, :width, :height)
    def self.of(across, down) = new(x: across.start, y: down.start, width: across.length, height: down.length)

    def self.around(boxes) = of(Span.around(boxes.map(&:across)), downs(boxes))

    private_class_method def self.downs(boxes) = Span.around(boxes.map(&:down))

    def across = Span.new(x, width)

    def down = Span.new(y, height)

    def right = across.finish

    def bottom = down.finish

    def center_x = across.middle

    def center_y = down.middle

    def cut_across(left, right) = Box.of(across.cut(left, right), down)

    def cut_down(top, bottom) = Box.of(across, down.cut(top, bottom))

    def inset(amount) = Box.of(across.inset(amount), down.inset(amount))
  end
end
