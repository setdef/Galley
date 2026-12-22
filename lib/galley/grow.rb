# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Grow < Data.define(:from, :most)
    def size(&fits) = grows?(fits) ? with(from: larger).size(&fits) : from

    private def grows?(fits) = from < most && fits.call(larger)

    private def larger = from + 1
  end
end
