# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Fitting < Data.define(:room, :scales, :blocks, :dropped)
    def self.of(room, scales, blocks) = new(room, scales, blocks, Dropping.new(room, blocks.call(scales.last)).names)

    def places(stack) = stack.place(kept(scale), scale:)

    private def scale = scales.find { fits_at?(it) } || scales.last

    private def fits_at?(scale) = room.holds?(kept(scale))

    private def kept(scale) = blocks.call(scale).reject { dropped.include?(it.name) }
  end
  private_constant :Fitting
end
