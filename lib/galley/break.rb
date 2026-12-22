# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Break < Data.define(:lines)
    def fixed(fixing) = wrong? ? [kept, *fixing.lines(carried)] : [line, *fixing.fixed(rest)]

    private def wrong? = rest.any? && Fixing.wrong?(line, following)

    private def following = rest.first.to_s

    private def line = lines.first.to_s

    private def rest = lines.drop(1)

    private def kept = line[0..-2].to_s

    private def carried = line[-1].to_s + rest.join
  end
  private_constant :Break
end
