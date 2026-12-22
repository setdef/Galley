# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Squeeze < Data.define(:lineup, :room)
    def widths = lineup.widths.transform_values { it * factor }

    private def factor = [left / lineup.total, 1.0].min

    private def left = room - lineup.gaps
  end
  private_constant :Squeeze
end
