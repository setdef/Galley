# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Span < Data.define(:start, :length)
    def self.between(from, to) = new(from, [to - from, 0.0].max)

    def self.about(point, before, after) = new(point - before, before + after)

    def self.around(spans) = between(spans.map(&:start).min, latest(spans))

    private_class_method def self.latest(spans) = spans.map(&:finish).max

    def finish = start + length

    def middle = start + (length / 2.0)

    def centered_on(point) = with(start: point - (length / 2.0))

    def cut(from, to) = Span.between([start, from].max, [finish, to].min)

    def inset(amount) = Span.new(start + amount, length - (2 * amount))
  end
end
