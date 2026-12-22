# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Places < Data.define(:boxes, :scale, :fits, :lines)
    def initialize(boxes:, scale:, fits:, lines: {}) = super

    def [](name) = boxes[name]

    def key?(name) = boxes.key?(name)

    def fits? = fits

    def bounds = (Box.around(boxes.values) unless boxes.empty?)

    def merge(other) = with(boxes: both(other, &:boxes), lines: both(other, &:lines), fits: both_fit?(other))

    private def both(other) = yield(self).merge(yield(other))

    private def both_fit?(other) = fits && other.fits?
  end
end
