# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Setting < Data.define(:text)
    def width = text.width

    def type = Type.of(text.font)

    def cell = text.cell

    def box(left, baseline) = type.line_box(Span.new(left, width), baseline)
  end
  private_constant :Setting
end
