# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "galley"
require "fonts"

# A caller can name the classes the README teaches, and no other, so the
# gem can change the classes that only its own classes use.
class SurfaceTest < Minitest::Test
  TAUGHT = %i[Block Box Grid Grow Kinsoku Line Places Row Shrink Span Spread Stack Text Type Wrap].freeze

  def test_a_caller_can_name_only_the_classes_the_readme_teaches = assert_equal TAUGHT, Galley.constants.sort

  def test_a_class_only_the_gem_uses_cant_be_named = assert_raises(NameError) { Galley::Texts }

  def test_a_block_doesnt_lay_out_a_run_of_blocks = refute_respond_to Galley::Block, :run

  def test_a_grid_is_made_only_from_its_first_cell = refute_respond_to Galley::Grid, :new

  def test_a_grid_doesnt_give_the_pitch_of_its_columns = refute_respond_to Galley::Grid.of(Galley::Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0), columns: 1), :across

  def test_a_text_doesnt_set_itself_apart_from_its_line = refute_respond_to Galley::Text.new(Fonts::Sans.new(10.0), "a"), :box

  def test_kinsoku_only_breaks_text_into_lines = assert_empty Galley::Kinsoku.singleton_methods - [:lines]

  def test_a_wrap_doesnt_say_whether_text_fits = refute_respond_to Galley::Wrap.within(1, &:size), :fits?

  def test_a_stack_doesnt_say_whether_blocks_fit = refute_respond_to Galley::Stack.new(space: Galley::Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0)), :fits?

  def test_a_row_doesnt_say_whether_widths_fit = refute_respond_to Galley::Row.new(space: Galley::Box.new(x: 0.0, y: 0.0, width: 1.0, height: 1.0)), :fits?

  def test_a_type_doesnt_give_its_line_height = refute_respond_to Galley::Type.new(ascent: 1.0, descent: 1.0, cap_height: 1.0), :line_height
end
