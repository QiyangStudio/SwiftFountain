import Foundation

/// A UTF-16 source range in a parsed Fountain document.
///
/// Ranges are measured against `FountainDocument.source`, after line endings
/// have been normalized to LF. UTF-16 offsets are used so callers can bridge
/// directly to `NSRange`, `NSString`, and Apple text-editing APIs.
public struct SourceRange: Sendable, Equatable {
    /// The zero-based UTF-16 offset of the range.
    public var location: Int

    /// The length of the range in UTF-16 code units.
    public var length: Int

    /// Creates a UTF-16 source range.
    public init(location: Int, length: Int) {
        self.location = location
        self.length = length
    }

    /// The first UTF-16 offset after the range.
    public var upperBound: Int {
        location + length
    }
}

/// The structural role assigned to a single Fountain source line.
public enum FountainLineKind: Sendable, Equatable {
    /// A title-page key line, such as `Title: Brick & Steel`.
    case titlePageKey

    /// A continuation value line in the title page.
    case titlePageValue

    /// A scene heading, such as `INT. HOUSE - DAY`.
    case sceneHeading

    /// Action prose.
    case action

    /// A character cue that begins a dialogue block.
    case characterCue

    /// A dialogue line.
    case dialogue

    /// A parenthetical inside a dialogue block.
    case parenthetical

    /// A transition line.
    case transition

    /// Centered text, written with `>` and `<`.
    case centered

    /// A lyric line, written with `~`.
    case lyric

    /// A section marker, written with one or more `#` characters.
    case section

    /// A synopsis marker, written with `=`.
    case synopsis

    /// A page break, written with three or more `=` characters.
    case pageBreak

    /// A blank or structurally hidden line.
    case empty
}

/// The kind of a source span that can be highlighted in an editor.
public enum FountainHighlightKind: Sendable, Equatable {
    case titlePageKey
    case titlePageValue
    case sceneHeading
    case action
    case characterCue
    case dialogue
    case parenthetical
    case transition
    case centered
    case lyric
    case section
    case synopsis
    case pageBreak
    case note
    case boneyard
}

/// The kind of inline Fountain emphasis applied to a source span.
public enum FountainInlineStyleKind: Sendable, Equatable {
    /// Text enclosed in single asterisks.
    case italic

    /// Text enclosed in double asterisks.
    case bold

    /// Text enclosed in triple asterisks.
    case boldItalic

    /// Text enclosed in underscores.
    case underline
}

/// A parsed representation of one source line.
public struct FountainLine: Sendable, Equatable {
    /// The zero-based line number in `FountainDocument.source`.
    public var lineNumber: Int

    /// The original line text after document-level line-ending normalization.
    public var text: String

    /// The text intended for display after removing Fountain control markers.
    ///
    /// Examples include removing the leading `.` from a forced scene heading,
    /// removing `@` and trailing `^` from a character cue, and removing `~`
    /// from a lyric line. The original source remains available through `text`.
    public var displayText: String

    /// The structural kind assigned to the line.
    public var kind: FountainLineKind

    /// The UTF-16 range of the line in `FountainDocument.source`.
    public var range: SourceRange

    /// The parsed scene number for scene headings such as `#12#`, if present.
    public var sceneNumber: String?

    /// The section nesting depth for section lines, if applicable.
    ///
    /// A line beginning with `#` has depth `1`; `##` has depth `2`, and so on.
    public var sectionDepth: Int?

    /// Whether this character cue starts the right-hand side of dual dialogue.
    public var isDualDialogue: Bool

    /// Creates a parsed line model.
    public init(
        lineNumber: Int,
        text: String,
        kind: FountainLineKind,
        range: SourceRange,
        displayText: String? = nil,
        sceneNumber: String? = nil,
        sectionDepth: Int? = nil,
        isDualDialogue: Bool = false
    ) {
        self.lineNumber = lineNumber
        self.text = text
        self.displayText = displayText ?? text
        self.kind = kind
        self.range = range
        self.sceneNumber = sceneNumber
        self.sectionDepth = sectionDepth
        self.isDualDialogue = isDualDialogue
    }
}

/// A source span for line-level or block-level editor highlighting.
public struct FountainHighlight: Sendable, Equatable {
    /// The semantic kind of the highlighted span.
    public var kind: FountainHighlightKind

    /// The UTF-16 range of the highlighted span in `FountainDocument.source`.
    public var range: SourceRange

    /// Creates a highlight span.
    public init(kind: FountainHighlightKind, range: SourceRange) {
        self.kind = kind
        self.range = range
    }
}

/// A source span styled by Fountain inline emphasis.
public struct FountainInlineStyle: Sendable, Equatable {
    /// The inline style kind.
    public var kind: FountainInlineStyleKind

    /// The UTF-16 range of the styled content, excluding emphasis delimiters.
    public var range: SourceRange

    /// Creates an inline style span.
    public init(kind: FountainInlineStyleKind, range: SourceRange) {
        self.kind = kind
        self.range = range
    }
}

/// A parsed title-page key and its values.
public struct TitlePageEntry: Sendable, Equatable {
    /// The title-page key without its trailing colon.
    public var key: String

    /// The inline value and continuation values for the key.
    public var values: [String]

    /// Creates a title-page entry.
    public init(key: String, values: [String]) {
        self.key = key
        self.values = values
    }
}

/// The result of parsing a Fountain source string.
public struct FountainDocument: Sendable, Equatable {
    /// The normalized Fountain source.
    ///
    /// `CRLF` and `CR` line endings are normalized to `LF` before parsing.
    public var source: String

    /// Parsed line models in source order.
    public var lines: [FountainLine]

    /// Line-level and block-level highlight spans in source order.
    ///
    /// When two highlights begin at the same location, broader ranges are
    /// ordered first so callers can apply spans in array order and let narrower
    /// note or boneyard spans remain visible.
    public var highlights: [FountainHighlight]

    /// Inline emphasis spans in source order.
    public var inlineStyles: [FountainInlineStyle]

    /// Parsed title-page entries from the start of the document.
    public var titlePage: [TitlePageEntry]

    /// Extracted note payloads, without the surrounding `[[` and `]]`.
    public var notes: [String]

    /// Creates a parsed Fountain document.
    public init(
        source: String,
        lines: [FountainLine],
        highlights: [FountainHighlight],
        inlineStyles: [FountainInlineStyle] = [],
        titlePage: [TitlePageEntry],
        notes: [String]
    ) {
        self.source = source
        self.lines = lines
        self.highlights = highlights
        self.inlineStyles = inlineStyles
        self.titlePage = titlePage
        self.notes = notes
    }
}

