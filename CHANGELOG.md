# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- `Galley::Box` and `Galley::Span`: a rectangle that you can cut, inset, or wrap around others, and where it starts and how long it is along one axis.
- `Galley::Line` and `Galley::Text`: text set in the fonts you give it, on a baseline, with the box of the line, of its capitals, and of each of its columns. A font is any object with `ascent`, `descent`, `cap_height`, and `width(text)`.
- `Galley::Type`: a typeface at one size, measured by you or taken from a font.
- `Galley::Stack`: blocks and lines of type one under another. It shrinks them until they fit, and leaves out the least needed `Galley::Block` when nothing else fits.
- `Galley::Places`: where each thing in a stack goes, asked for by name.
- `Galley::Row`: things side by side, centered or from the left, squeezed when they're too wide.
- `Galley::Grid`: cells of one size in rows, centered on a point or filling a space.
- `Galley::Spread`: things a step apart about a middle, closer together when there are many.
- `Galley::Shrink` and `Galley::Grow`: the largest size of type that fits.
- `Galley::Wrap`: text broken into lines that fit a width, filled, balanced, or with an indent kept.
- `Galley::Kinsoku`: Japanese line breaks fixed by the kinsoku shori rules.

[Unreleased]: https://github.com/setdef/Galley/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Galley/releases/tag/v0.1.0
