# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Dropping < Data.define(:room, :blocks)
    def names = optional.each_with_object([]) do |block, names|
      break names if room.holds?(without(names))

      names << block.name
    end

    private def optional = blocks.select(&:drop).sort_by { it.drop.to_f }

    private def without(names) = blocks.reject { names.include?(it.name) }
  end
  private_constant :Dropping
end
