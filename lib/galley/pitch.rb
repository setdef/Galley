# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Pitch < Data.define(:first, :gap)
    def at(index) = first.with(start: start_of(index))

    def length(count) = (count * first.length) + gaps(count)

    def divided(count) = with(first: first.with(length: share(count)))

    def centered_on(point, count) = with(first: first.with(start: point - (length(count) / 2.0)))

    private def start_of(index) = first.start + (step * index)

    private def step = first.length + gap

    private def gaps(count) = gap * (count - 1)

    private def share(count) = (first.length - gaps(count)) / count
  end
  private_constant :Pitch
end
