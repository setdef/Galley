# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Filling < Data.define(:fits, :lines)
    def add(word) = joins?(word) ? with(lines: [*lines[0...-1], joined(word)]) : with(lines: [*lines, word])

    private def joins?(word) = lines.any? && fits.call(joined(word))

    private def joined(word) = "#{lines.last} #{word}"
  end
  private_constant :Filling
end
