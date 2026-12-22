# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Line < Data.define(:texts, :left, :baseline)
    def self.of(font, string) = new(texts: { text: Text.new(font, string) })

    def initialize(texts:, left: 0.0, baseline: 0.0) = super

    def width = set.width

    def fits?(room) = width <= room

    def at(point, baseline: self.baseline, align: :start) = across(Span.new(point, 0.0), baseline:, align:)

    def across(space, baseline: self.baseline, align: :start) = with(left: Align.call(align, space, width), baseline:)

    def [](name) = set.boxes(left, baseline)[name]

    def box = type.line_box(span, baseline)

    def caps = type.caps_box(span, baseline)

    def column(index) = set.column(left, baseline, index)

    def columns_within(room) = set.columns_within(room)

    def block(name, by:, gap: 0.0) = Standing.new(name, self, by, gap)

    private def span = Span.new(left, width)

    private def type = set.type

    private def set = Texts.new(texts)
  end
end
