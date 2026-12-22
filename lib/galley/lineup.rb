# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Lineup < Data.define(:widths, :gap)
    def length = total + gaps

    def total = widths.values.sum

    def gaps = gap * (widths.size - 1)

    def squeezed(room) = with(widths: Squeeze.new(self, room).widths)

    def starts(from) = widths.empty? ? {} : { first => from, **rest.starts(from + advance) }

    def starts_in(span, align) = starts(Align.call(align, span, length))

    private def first = widths.keys.first

    private def advance = widths.values.first + gap

    private def rest = with(widths: widths.drop(1).to_h)
  end
  private_constant :Lineup
end
