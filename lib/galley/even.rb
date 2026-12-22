# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Even < Data.define(:names, :step)
    def about(middle) = placed(middle) { |point, index| point + ((index - half) * step) }

    def from(middle) = placed(middle - reach) { |first, index| first + (index * step) }

    private def half = steps / 2.0

    private def reach = steps * step / 2.0

    private def steps = names.size - 1

    private def placed(first) = names.each_with_index.to_h { |name, index| [name, yield(first, index)] }
  end
  private_constant :Even
end
