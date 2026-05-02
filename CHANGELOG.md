# Changelog

All notable changes to SwiftFountain will be documented in this file.

## Unreleased

No unreleased changes.

## 0.2.0 - 2026-05-02

### Added

- Full Fountain syntax-oriented parser tests for scene headings, title pages, transitions, character cues, notes, boneyards, page breaks, emphasis, line endings, and UTF-16 ranges.
- Structured parser output for display text, scene numbers, section depth, dual dialogue, and inline emphasis spans.
- Separate `SwiftFountain` and `SwiftFountainSwiftUI` products.
- GitHub Actions CI, issue templates, pull request template, contribution guide, code of conduct, and security policy.
- Swift documentation comments for public API and selected parser internals.

### Changed

- The core parser target remains Foundation-only.
- The optional SwiftUI demo target is isolated in `SwiftFountainSwiftUI`.
- The main parser implementation was split into focused source files for models, parser flow, sanitization, title-page parsing, line parsing, inline styles, and shared support.

### Fixed

- Title-page parsing no longer consumes screenplay lines such as `CUT TO:` when they do not have a value.
