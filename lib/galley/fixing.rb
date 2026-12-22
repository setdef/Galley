# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Fixing < Data.define(:wrap)
    def self.wrong?(line, following) = line.size > 1 && (starts_wrong?(following) || ends_wrong?(line))

    private_class_method def self.starts_wrong?(line) = Kinsoku::NOT_AT_START.include?(line[0].to_s)

    private_class_method def self.ends_wrong?(line) = Kinsoku::NOT_AT_END.include?(line[-1].to_s)

    def lines(text) = fixed(wrap.call(text))

    def fixed(lines) = lines.empty? ? [] : Break.new(lines).fixed(self)
  end
  private_constant :Fixing
end
