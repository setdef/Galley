# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Hang < Data.define(:wrap, :line)
    def lines = narrower.broken(line.strip).map { indent + it }

    private def narrower = wrap.with(room: wrap.room - indented)

    private def indented = wrap.width.call(indent)

    private def indent = line[/\A */].to_s
  end
  private_constant :Hang
end
