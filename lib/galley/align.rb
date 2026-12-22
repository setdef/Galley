# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Galley
  module Align
    def self.start(span, _length) = span.start

    def self.center(span, length) = span.start + [(span.length - length) / 2.0, 0.0].max

    def self.middle(span, length) = span.start + ((span.length - length) / 2.0)

    def self.finish(span, length) = span.finish - length

    def self.call(name, span, length) = public_send(name, span, length)
  end
  private_constant :Align
end
