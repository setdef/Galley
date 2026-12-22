# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Shrink < Data.define(:from, :least)
    def self.largest(sizes, &fits) = sizes.sort.reverse_each.find(&fits)

    def size(&fits) = shrinks?(fits) ? smaller.size(&fits) : from

    def fitting(&fits) = size(&fits).then { it if fits.call(it) }

    private def smaller = with(from: from - 1)

    private def shrinks?(fits) = from > least && !fits.call(from)
  end
end
