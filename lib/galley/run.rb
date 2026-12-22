# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Run < Data.define(:lengths, :gaps)
    def self.of(blocks) = new(blocks.map(&:height), blocks.map(&:gap))

    def length = lengths.sum + gaps.drop(1).sum

    def starts(from) = lengths.empty? ? [] : [from, *rest.starts(following(from))]

    def starts_in(span, align) = starts(Align.call(align, span, length))

    private def following(from) = from + lengths.first + next_gap

    private def next_gap = gaps.fetch(1, 0.0)

    private def rest = Run.new(lengths.drop(1), gaps.drop(1))
  end
  private_constant :Run
end
