# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Row < Data.define(:space, :gap, :align)
    def initialize(space:, gap: 0.0, align: :middle) = super

    private def fits?(widths) = lineup(widths).length <= space.width + Stack::SLACK

    def place(widths) = Places.new(boxes: boxes(widths), scale: 1.0, fits: fits?(widths))

    def squeezed(widths) = lineup(widths).squeezed(space.width).widths

    private def lineup(widths) = Lineup.new(widths, gap)

    private def boxes(widths) = starts(widths).to_h { |name, left| [name, space.with(x: left, width: widths.fetch(name))] }

    private def starts(widths) = lineup(widths).starts_in(space.across, align)
  end
end
