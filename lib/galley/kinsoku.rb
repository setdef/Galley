# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Kinsoku
    NOT_AT_START = "、。，．・：；？！ー～）」』】〕〉》｝］」ゝゞヽヾぁぃぅぇぉっゃゅょゎァィゥェォッャュョヮヵヶ)]}”’,.!?:;"
    NOT_AT_END = "（「『【〔〈《｛［(“‘[{"

    def self.lines(text, &wrap) = Fixing.new(wrap).lines(text)
  end
end
