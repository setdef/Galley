# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"

# The gem doesn't list Fount, so the gem's own Steep target doesn't see the
# seam between them, such as Fount's Font standing in where the gem asks for a
# _Font. The seams target of tasks/seams/Steepfile loads the signatures of both
# together and checks the seam. Each test breaks the seam in a copy of the
# signatures and expects Steep to report it.
class SeamsTest < Minitest::Test
  parallelize_me!

  ROOT = File.expand_path("../..", __dir__)

  def test_the_unbroken_seam_passes = assert_equal [0, ""], check

  def test_a_font_without_a_method_the_gem_asks_for_fails = assert_fails("fount/sig/fount/font.rbs", "def cap_height:", "def capital_height:")

  def test_a_font_that_answers_another_type_than_the_gem_asks_for_fails = assert_fails("fount/sig/fount/font.rbs", "def width: (String text) -> Float", "def width: (String text) -> Integer")

  def test_a_font_that_the_gem_asks_more_of_fails = assert_fails("sig/galley/font.rbs", "def width: (String text) -> Float", "def width: (String text) -> Float\n      def baseline: () -> Float")

  private def assert_fails(path, from, to)
    Dir.mktmpdir("galley-seams-") do |copy|
      copy_to(copy)
      broken = File.join(copy, path)
      source = File.read(broken)
      assert_includes source, from, "#{path} no longer holds the text this test breaks"
      File.write(broken, source.sub(from, to))
      status, output = check(copy, "FOUNT_SIG" => File.join(copy, "fount", "sig"))
      assert_equal 1, status, output
    end
  end

  private def copy_to(copy)
    FileUtils.mkdir_p(File.join(copy, "tasks", "lib"))
    FileUtils.mkdir_p(File.join(copy, "fount"))
    FileUtils.cp_r(File.join(Gem.loaded_specs.fetch("fount").full_gem_path, "sig"), File.join(copy, "fount"))
    FileUtils.cp_r(File.join(ROOT, "tasks", "seams"), File.join(copy, "tasks"))
    FileUtils.cp_r(File.join(ROOT, "tasks", "lib", "gate"), File.join(copy, "tasks", "lib"))
    FileUtils.cp_r(File.join(ROOT, "sig"), copy)
  end

  private def check(base = ROOT, variables = {})
    output, status = Open3.capture2e(variables, Gem.ruby, "-S", "steep", "check", "--steepfile=#{File.join(base, 'tasks', 'seams', 'Steepfile')}")
    [status.exitstatus, status.success? ? "" : output]
  end
end
