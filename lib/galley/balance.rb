# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Balance < Data.define(:wrap, :text, :fewest)
    def lines = evened || fewest

    private def evened = attempts.find { even?(it) }

    private def attempts = tries.lazy.map { within(it) }

    private def even?(lines) = lines.size == fewest.size

    private def within(room) = wrap.with(room:).lines(text)

    private def tries = (narrowest..room).step(stride)

    private def narrowest = (room * 0.5).floor

    private def stride = [room / 50, 1].max

    private def room = wrap.room
  end
  private_constant :Balance
end
