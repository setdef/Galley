# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Steep checks this module against the signatures of the gem and of Fount, and
# nothing runs it.
module Seams
  def self.type_of(font) = Galley::Type.of(font)
end
