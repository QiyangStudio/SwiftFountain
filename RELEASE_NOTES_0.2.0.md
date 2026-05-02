# SwiftFountain 0.2.0

Second public release.

## Added

- Full Fountain syntax-oriented parser tests for scene headings, title pages, transitions, character cues, notes, boneyards, page breaks, emphasis, line endings, and UTF-16 ranges.
- Structured line output:
  - `displayText`
  - `sceneNumber`
  - `sectionDepth`
  - `isDualDialogue`
- Inline emphasis output:
  - `FountainInlineStyle`
  - `FountainInlineStyleKind`
- Separate SwiftPM products:
  - `SwiftFountain`
  - `SwiftFountainSwiftUI`
- Public API documentation comments.
- Open-source project infrastructure:
  - GitHub Actions CI
  - Dependabot
  - Issue templates
  - Pull request template
  - Contribution guide
  - Code of conduct
  - Security policy
  - Changelog

## Changed

- The core parser target is now Foundation-only.
- The SwiftUI demo view moved into the optional `SwiftFountainSwiftUI` product.
- The parser implementation was split into focused source files:
  - `Models.swift`
  - `FountainParser.swift`
  - `Sanitizer.swift`
  - `TitlePageParser.swift`
  - `LineParsing.swift`
  - `InlineStyleParser.swift`
  - `ParserSupport.swift`
- README installation examples now point at `0.2.0`.

## Fixed

- Title-page parsing no longer consumes screenplay lines such as `CUT TO:` when they do not have a value.
- Unclosed boneyards are excluded from structural parsing through EOF.
- Overlapping highlights are ordered so narrower note and boneyard spans can remain visible when applied after broader line highlights.

## Validation

- Swift Testing suite passes on Swift 6.0+.
- 26 parser tests cover Fountain syntax behavior and edge cases.
