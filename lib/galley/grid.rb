# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Grid < Data.define(:across, :down, :columns)
    private_class_method :new, :[]
    private :across, :down, :columns

    def self.of(cell, columns:, gap: 0.0) = new(across: Pitch.new(cell.across, gap), down: Pitch.new(cell.down, gap), columns:)

    def box(column, row) = Box.of(across.at(column), down.at(row))

    def divided(rows: 1) = with(across: across.divided(columns), down: down.divided(rows))

    def centered_on(point) = with(across: across.centered_on(point, columns))

    def place(names) = Cells.new(names, columns).places { self }

    def centered(names, on:) = Cells.new(names, columns).places { |size| with(across: across.centered_on(on, size)) }
  end
end
