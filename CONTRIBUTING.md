# Contributing

Thanks for considering a contribution to SwiftFountain.

## Development Setup

Requirements:

- Swift 6.0 or newer
- macOS with Xcode command line tools for the SwiftUI demo target

Run the test suite:

```bash
swift test
```

Run coverage locally:

```bash
swift test --enable-code-coverage
```

## Project Layout

- `Sources/SwiftFountain`: core Foundation-only Fountain parser.
- `Sources/SwiftFountainSwiftUI`: optional SwiftUI demo view.
- `Tests/SwiftFountainTests`: parser behavior and Fountain syntax coverage.

## Contribution Guidelines

- Keep parser changes covered by focused tests with minimal Fountain inputs.
- Prefer additive public API changes unless a breaking change is clearly justified.
- Preserve UTF-16 range semantics for all source ranges.
- Keep the core `SwiftFountain` target independent of SwiftUI.
- Update `README.md` or `CHANGELOG.md` when behavior or public API changes.

## Pull Request Checklist

- `swift test` passes.
- New parser behavior has regression tests.
- Public API changes are documented.
- The change does not move SwiftUI-only code into the core parser target.
