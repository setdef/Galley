# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Text < Data.define(:font, :string, :width, :cell)
    def initialize(font:, string:, width: font.width(string), cell: Cell.new(font).width) = super
  end
end
