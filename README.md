# SwiftFountain

[![CI](https://github.com/QiyangDev/SwiftFountain/actions/workflows/ci.yml/badge.svg)](https://github.com/QiyangDev/SwiftFountain/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Swift](https://img.shields.io/badge/Swift-6.0%2B-orange.svg)](Package.swift)

SwiftFountain is a modern Swift library for parsing [Fountain](https://fountain.io/syntax/) screenplay text and producing data structures that are directly usable for editors, outline views, and syntax highlighting.

The core parser is Foundation-only. The SwiftUI demo view is shipped as a
separate optional product so parser users do not need to depend on SwiftUI.

## Features

- Parse Fountain source into line-level semantic kinds (`sceneHeading`, `dialogue`, `transition`, etc.)
- Emit UTF-16 based source ranges for each line and highlight span
- Extract display text with Fountain control markers removed
- Extract scene numbers and dual-dialogue character cues
- Extract nested section depth for outline/navigation views
- Parse inline emphasis spans for italic, bold, bold italic, and underline
- Extract title-page metadata and note payloads
- Detect note (`[[...]]`) and boneyard (`/*...*/`) regions for editor highlighting
- Provide an optional SwiftUI 26+ demo view for attributed-text editing

## Installation (SwiftPM)

Add the package dependency in Xcode or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/QiyangDev/SwiftFountain.git", from: "0.2.0")
]
```

Use the core parser product for app, server, command-line, or editor logic:

```swift
.product(name: "SwiftFountain", package: "SwiftFountain")
```

Use the optional SwiftUI demo product only when you want the bundled
`FountainHighlightDemoView`:

```swift
.product(name: "SwiftFountainSwiftUI", package: "SwiftFountain")
```

The package manifest supports SwiftPM 6.0+ and declares these minimum platforms:
macOS 12, iOS 15, tvOS 15, and watchOS 8. The parser target depends only on
Foundation. The SwiftUI demo product is isolated in its own target and its demo
view is available only with SwiftUI 26+ APIs.

## Products

| Product | Import | Purpose |
| --- | --- | --- |
| `SwiftFountain` | `import SwiftFountain` | Foundation-only parser and data model |
| `SwiftFountainSwiftUI` | `import SwiftFountainSwiftUI` | Optional SwiftUI demo highlighting view |

## Quick Start

```swift
import SwiftFountain

let parser = FountainParser()
let document = parser.parse("""
INT. OFFICE - DAY

ALICE
Hello.
""")

for line in document.lines {
    print(line.lineNumber, line.kind, line.range)
}

for highlight in document.highlights {
    print(highlight.kind, highlight.range)
}

for style in document.inlineStyles {
    print(style.kind, style.range)
}
```

## Public API

Core parser model:

- `FountainParser`
- `FountainDocument`
- `FountainLine`, `FountainLineKind`
- `FountainHighlight`, `FountainHighlightKind`
- `FountainInlineStyle`, `FountainInlineStyleKind`
- `SourceRange`
- `TitlePageEntry`

Optional SwiftUI demo components from the `SwiftFountainSwiftUI` product:

- `FountainHighlightDemoView`
- `FountainHighlightTheme`

## Parser Behavior

`FountainParser` normalizes CRLF and CR line endings to LF before parsing.
Every `SourceRange` uses UTF-16 offsets against `FountainDocument.source`, which
makes the ranges directly usable with `NSString`, `NSRange`, and many Apple text
editing APIs.

The parser emits two levels of highlighting:

- Line-level highlights for screenplay structure, such as scene headings,
  character cues, dialogue, lyrics, sections, and page breaks.
- Inline or multi-line highlights for Fountain notes (`[[...]]`) and boneyards
  (`/*...*/`).

It also emits `inlineStyles` for Fountain emphasis:

- `*italic*`
- `**bold**`
- `***bold italic***`
- `_underline_`

Emphasis parsing follows Fountain's Markdown-inspired rules: escaped markers are
ignored, spaces next to emphasis markers are significant, and emphasis does not
cross line breaks. Notes and boneyards are excluded from emphasis parsing.

Each `FountainLine` includes both the original `text` and a `displayText` value
with Fountain control markers removed, such as `.`, `!`, `@`, `>`, `<`, `~`, and
the trailing dual-dialogue caret. Scene headings also expose a parsed
`sceneNumber`, character cues expose `isDualDialogue`, and section lines expose
`sectionDepth`.

When highlights overlap at the same location, broader ranges are ordered before
narrower ranges. This lets UI code apply highlights in array order while keeping
inline notes and boneyards visible on top of line-level styling.

Closed boneyards are excluded from structural parsing. If a boneyard is left
unclosed, the parser treats the rest of the document as boneyard content for
highlighting and structural classification.

## SwiftUI Demo View

`FountainHighlightDemoView` uses `TextEditor` with `AttributedString` and is gated to:

- iOS 26+
- macOS 26+
- tvOS 26+
- watchOS 26+

The parser itself is platform-agnostic and available wherever Foundation is available.

## Development

Run tests:

```bash
swift test
```

Run tests with coverage:

```bash
swift test --enable-code-coverage
```

## Project Status

SwiftFountain is early and source-stable only within tagged releases. The parser
is covered by specification-oriented tests for the Fountain syntax features it
exposes, but formatting/export targets such as PDF, HTML, and FDX are out of
scope for the current package.

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before
opening a pull request. Parser changes should include minimal Fountain inputs as
regression tests.

## Security

To report a vulnerability or denial-of-service input, see
[SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE).
