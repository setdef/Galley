# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Breaking < Data.define(:fits, :parts)
    def self.pieces(word, fits) = word.each_char.reduce(new(fits, [""])) { |breaking, char| breaking.add(char) }.parts

    def add(char) = with(parts: joins?(char) ? [*before, last + char] : [*parts, char])

    private def joins?(char) = fits.call(last + char) || last.empty?

    private def before = parts.take(parts.size - 1)

    private def last = parts.last.to_s
  end
  private_constant :Breaking
end
