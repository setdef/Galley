# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Room < Data.define(:extent)
    def holds?(blocks) = Run.of(blocks).length <= extent + Stack::SLACK
  end
  private_constant :Room
end
