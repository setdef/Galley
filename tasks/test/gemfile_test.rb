# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"

# Fount isn't on RubyGems.org, so the Gemfile takes it from GitHub, for the
# check that reads its signatures. A gem
# that listed it would hand every program that uses the gem a dependency that
# no server serves, and a Gemfile that put it in no group would install it for
# programs that run the gem.
class GemfileTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_the_gem_doesnt_depend_on_fount_when_it_runs = Dir.glob("*.gemspec", base: ROOT).each do |gemspec|
    names = Gem::Specification.load(File.join(ROOT, gemspec)).runtime_dependencies.map(&:name)

    refute_includes names, "fount", gemspec
  end

  def test_fount_is_a_dependency_of_the_checks_alone
    fount = Bundler::Definition.build(File.join(ROOT, "Gemfile"), File.join(ROOT, "Gemfile.lock"), nil).dependencies.find { it.name == "fount" }

    assert_equal [:check], fount.groups
  end
end
