# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Spread < Data.define(:middle, :step, :widest)
    def initialize(middle:, step:, widest: Float::INFINITY) = super

    def step_for(count) = (count < 2) ? step : narrowed(count)

    def centers(names) = Even.new(names, step_for(names.size)).about(middle)

    def from_first(names) = Even.new(names, step_for(names.size)).from(middle)

    private def narrowed(count) = [step, widest / (count - 1.0)].min
  end
end
