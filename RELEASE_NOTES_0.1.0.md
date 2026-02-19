# SwiftFountain 0.1.0

Initial public release.

## Added

- New Fountain parser focused on editor/highlighting workflows.
- Line-level semantic output:
  - `FountainLine`
  - `FountainLineKind`
- Highlight span output with source ranges:
  - `FountainHighlight`
  - `FountainHighlightKind`
  - `SourceRange`
- Title-page extraction with `TitlePageEntry`.
- Note extraction (`[[...]]`) and boneyard span detection (`/*...*/`).
- SwiftUI 26+ attributed-text demo view:
  - `FountainHighlightDemoView`
  - `FountainHighlightTheme`

## Behavior Notes

- Newline normalization (`CRLF`/`CR` -> `LF`) is applied before parsing.
- Transition lines ending with trailing whitespace after `TO:` are treated as action (per Fountain convention).
- Unclosed notes stop at a double-blank-line boundary to avoid swallowing subsequent screenplay content.

## Validation

- Swift Testing suite passes on Swift 6.2.
