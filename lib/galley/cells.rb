# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Cells < Data.define(:names, :columns)
    def places(&) = Places.new(boxes: boxes(&).to_h, scale: 1.0, fits: true)

    private def boxes = tiers.flat_map { it.in(yield(it.size)) }

    private def tiers = Tier.split(names, columns)
  end
  private_constant :Cells
end
