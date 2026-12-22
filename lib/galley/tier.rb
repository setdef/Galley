# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Tier < Data.define(:names, :index)
    def self.split(names, columns) = names.each_slice(columns).with_index.map { |row, index| new(row, index) }

    def size = names.size

    def in(grid) = names.each_with_index.map { |name, column| [name, grid.box(column, index)] }
  end
  private_constant :Tier
end
