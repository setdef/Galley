# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  class Wrap < Data.define(:room, :width)
    def self.within(room, &width) = new(room, width)

    def lines(text) = text.split.reduce(Filling.new(fitting, [])) { |filling, word| filling.add(word) }.lines

    def balanced(text) = lines(text).then { |lines| (lines.size < 2) ? lines : Balance.new(self, text, lines).lines }

    def broken(text) = lines(text).flat_map { fits?(it) ? [it] : broken_word(it) }

    def hanging(line) = Hang.new(self, line).lines

    private def fits?(text) = width.call(text) <= room

    private def broken_word(word) = Breaking.pieces(word, fitting)

    private def fitting = -> (text) { fits?(text) }
  end
end
