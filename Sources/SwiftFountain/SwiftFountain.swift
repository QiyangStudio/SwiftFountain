import Foundation

public struct SourceRange: Sendable, Equatable {
    public var location: Int
    public var length: Int

    public init(location: Int, length: Int) {
        self.location = location
        self.length = length
    }

    public var upperBound: Int {
        location + length
    }
}

public enum FountainLineKind: Sendable, Equatable {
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
    case empty
}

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

public struct FountainLine: Sendable, Equatable {
    public var lineNumber: Int
    public var text: String
    public var kind: FountainLineKind
    public var range: SourceRange

    public init(
        lineNumber: Int,
        text: String,
        kind: FountainLineKind,
        range: SourceRange
    ) {
        self.lineNumber = lineNumber
        self.text = text
        self.kind = kind
        self.range = range
    }
}

public struct FountainHighlight: Sendable, Equatable {
    public var kind: FountainHighlightKind
    public var range: SourceRange

    public init(kind: FountainHighlightKind, range: SourceRange) {
        self.kind = kind
        self.range = range
    }
}

public struct TitlePageEntry: Sendable, Equatable {
    public var key: String
    public var values: [String]

    public init(key: String, values: [String]) {
        self.key = key
        self.values = values
    }
}

public struct FountainDocument: Sendable, Equatable {
    public var source: String
    public var lines: [FountainLine]
    public var highlights: [FountainHighlight]
    public var titlePage: [TitlePageEntry]
    public var notes: [String]

    public init(
        source: String,
        lines: [FountainLine],
        highlights: [FountainHighlight],
        titlePage: [TitlePageEntry],
        notes: [String]
    ) {
        self.source = source
        self.lines = lines
        self.highlights = highlights
        self.titlePage = titlePage
        self.notes = notes
    }
}

public struct FountainParser: Sendable {
    public init() {}

    public func parse(_ source: String) -> FountainDocument {
        let normalizedSource =
            source
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        let sanitized = sanitizeForStructuralParsing(normalizedSource)

        let lines = normalizedSource.split(
            separator: "\n",
            omittingEmptySubsequences: false
        ).map(String.init)
        let structuralLines = sanitized.cleanedSource.split(
            separator: "\n",
            omittingEmptySubsequences: false
        ).map(String.init)

        let lineStarts = lineStartOffsets(for: lines)
        let blankLineMap = structuralLines.map(isBlankLine)
        var kinds = Array(
            repeating: FountainLineKind.action,
            count: lines.count
        )

        for index in lines.indices where blankLineMap[index] {
            kinds[index] = .empty
        }

        var parseIndex = 0
        let titlePage = parseTitlePage(
            originalLines: lines,
            structuralLines: structuralLines,
            blankLineMap: blankLineMap,
            kinds: &kinds,
            index: &parseIndex
        )

        while parseIndex < lines.count {
            if blankLineMap[parseIndex] {
                kinds[parseIndex] = .empty
                parseIndex += 1
                continue
            }

            let rawLine = lines[parseIndex]
            let normalizedLine = normalizedLineForElement(
                structuralLines[parseIndex]
            )
            let context = ParseContext(
                blankLineMap: blankLineMap,
                index: parseIndex
            )

            if parseSection(normalizedLine) != nil {
                kinds[parseIndex] = .section
                parseIndex += 1
                continue
            }

            if parseSynopsis(normalizedLine) != nil {
                kinds[parseIndex] = .synopsis
                parseIndex += 1
                continue
            }

            if isPageBreak(normalizedLine) {
                kinds[parseIndex] = .pageBreak
                parseIndex += 1
                continue
            }

            if parseForcedSceneHeading(normalizedLine) != nil
                || isAutomaticSceneHeading(normalizedLine, context: context)
            {
                kinds[parseIndex] = .sceneHeading
                parseIndex += 1
                continue
            }

            if parseTransition(
                rawLine: rawLine,
                normalizedLine: normalizedLine,
                context: context
            ) != nil {
                kinds[parseIndex] = .transition
                parseIndex += 1
                continue
            }

            if parseCentered(normalizedLine) != nil {
                kinds[parseIndex] = .centered
                parseIndex += 1
                continue
            }

            if parseLyric(normalizedLine) != nil {
                kinds[parseIndex] = .lyric
                parseIndex += 1
                continue
            }

            if parseCharacterCue(normalizedLine, context: context) != nil {
                kinds[parseIndex] = .characterCue
                parseIndex += 1
                while parseIndex < lines.count, !blankLineMap[parseIndex] {
                    let dialogueLine = normalizedLineForElement(
                        structuralLines[parseIndex]
                    )
                    if dialogueLine.hasPrefix("("), dialogueLine.hasSuffix(")"),
                        dialogueLine.count >= 2
                    {
                        kinds[parseIndex] = .parenthetical
                    } else {
                        kinds[parseIndex] = .dialogue
                    }
                    parseIndex += 1
                }
                continue
            }

            kinds[parseIndex] = .action
            parseIndex += 1
        }

        var lineModels: [FountainLine] = []
        lineModels.reserveCapacity(lines.count)
        var highlights: [FountainHighlight] = []
        highlights.reserveCapacity(
            lines.count + sanitized.noteRanges.count
                + sanitized.boneyardRanges.count
        )

        for lineNumber in lines.indices {
            let start = lineStarts[lineNumber]
            let length = lines[lineNumber].utf16.count
            let range = SourceRange(location: start, length: length)
            let line = FountainLine(
                lineNumber: lineNumber,
                text: lines[lineNumber],
                kind: kinds[lineNumber],
                range: range
            )
            lineModels.append(line)

            if let highlightKind = highlightKind(for: kinds[lineNumber]) {
                highlights.append(.init(kind: highlightKind, range: range))
            }
        }

        for range in sanitized.noteRanges {
            highlights.append(.init(kind: .note, range: range))
        }
        for range in sanitized.boneyardRanges {
            highlights.append(.init(kind: .boneyard, range: range))
        }
        highlights.sort { lhs, rhs in
            if lhs.range.location == rhs.range.location {
                return lhs.range.length < rhs.range.length
            }
            return lhs.range.location < rhs.range.location
        }

        return FountainDocument(
            source: normalizedSource,
            lines: lineModels,
            highlights: highlights,
            titlePage: titlePage,
            notes: sanitized.notes
        )
    }
}

private struct ParseContext {
    var blankLineMap: [Bool]
    var index: Int

    var previousIsBlank: Bool {
        guard index > 0 else { return true }
        return blankLineMap[index - 1]
    }

    var nextIsBlank: Bool {
        guard index + 1 < blankLineMap.count else { return true }
        return blankLineMap[index + 1]
    }
}

private struct CharacterCue {
    var name: String
}

private struct SanitizedDocument {
    var cleanedSource: String
    var notes: [String]
    var noteRanges: [SourceRange]
    var boneyardRanges: [SourceRange]
}

private enum CaptureMode {
    case note
    case boneyard
}

private func sanitizeForStructuralParsing(_ source: String) -> SanitizedDocument
{
    var output = ""
    output.reserveCapacity(source.utf16.count)

    var notes: [String] = []
    var noteRanges: [SourceRange] = []
    var boneyardRanges: [SourceRange] = []

    var cursor = source.startIndex
    var offset = 0
    var mode: CaptureMode?
    var captureBuffer = ""
    var noteInner = ""
    var captureStart = 0

    while cursor < source.endIndex {
        let char = source[cursor]
        let next = source.index(after: cursor)
        let hasNext = next < source.endIndex

        switch mode {
        case .note:
            if hasNext, char == "]", source[next] == "]" {
                captureBuffer.append("]]")
                noteRanges.append(
                    .init(
                        location: captureStart,
                        length: (offset + 2) - captureStart
                    )
                )
                notes.append(
                    noteInner.trimmingCharacters(in: .whitespacesAndNewlines)
                )
                output.append(maskPreservingNewlines(captureBuffer))

                mode = nil
                captureBuffer.removeAll(keepingCapacity: true)
                noteInner.removeAll(keepingCapacity: true)
                cursor = source.index(cursor, offsetBy: 2)
                offset += 2
                continue
            }

            captureBuffer.append(char)
            noteInner.append(char)
            if char == "\n",
                noteCrossesDoubleBlankLine(in: source, newlineIndex: cursor)
            {
                output.append(captureBuffer)
                mode = nil
                captureBuffer.removeAll(keepingCapacity: true)
                noteInner.removeAll(keepingCapacity: true)
            }
            cursor = next
            offset += char.utf16.count

        case .boneyard:
            if hasNext, char == "*", source[next] == "/" {
                captureBuffer.append("*/")
                boneyardRanges.append(
                    .init(
                        location: captureStart,
                        length: (offset + 2) - captureStart
                    )
                )
                output.append(maskPreservingNewlines(captureBuffer))
                mode = nil
                captureBuffer.removeAll(keepingCapacity: true)
                cursor = source.index(cursor, offsetBy: 2)
                offset += 2
                continue
            }

            captureBuffer.append(char)
            cursor = next
            offset += char.utf16.count

        case nil:
            if hasNext, char == "[", source[next] == "[" {
                mode = .note
                captureStart = offset
                captureBuffer = "[["
                noteInner.removeAll(keepingCapacity: true)
                cursor = source.index(cursor, offsetBy: 2)
                offset += 2
                continue
            }

            if hasNext, char == "/", source[next] == "*" {
                mode = .boneyard
                captureStart = offset
                captureBuffer = "/*"
                cursor = source.index(cursor, offsetBy: 2)
                offset += 2
                continue
            }

            output.append(char)
            cursor = next
            offset += char.utf16.count
        }
    }

    if let unresolved = mode {
        output.append(captureBuffer)
        if unresolved == .boneyard {
            boneyardRanges.append(
                .init(location: captureStart, length: offset - captureStart)
            )
        }
    }

    return SanitizedDocument(
        cleanedSource: output,
        notes: notes,
        noteRanges: noteRanges,
        boneyardRanges: boneyardRanges
    )
}

private func maskPreservingNewlines(_ value: String) -> String {
    var masked = ""
    masked.reserveCapacity(value.utf16.count)
    for char in value {
        masked.append(char == "\n" ? "\n" : " ")
    }
    return masked
}

private func noteCrossesDoubleBlankLine(
    in source: String,
    newlineIndex: String.Index
)
    -> Bool
{
    var cursor = source.index(after: newlineIndex)
    while cursor < source.endIndex {
        let char = source[cursor]
        if char == " " || char == "\t" {
            cursor = source.index(after: cursor)
            continue
        }
        if char == "\n" {
            return true
        }
        return false
    }
    return false
}

private func parseTitlePage(
    originalLines: [String],
    structuralLines: [String],
    blankLineMap: [Bool],
    kinds: inout [FountainLineKind],
    index: inout Int
) -> [TitlePageEntry] {
    let startIndex = index
    var entries: [TitlePageEntry] = []
    var touchedLineIndices: [Int] = []
    var cursor = index

    while cursor < structuralLines.count {
        if blankLineMap[cursor] {
            if entries.isEmpty {
                break
            }
            cursor += 1
            break
        }

        guard
            let match = titlePageKeyAndInlineValue(
                from: structuralLines[cursor]
            )
        else {
            if entries.isEmpty {
                return []
            }
            break
        }

        kinds[cursor] = .titlePageKey
        touchedLineIndices.append(cursor)
        var values = match.inlineValue.map { [$0] } ?? []
        var lookahead = cursor + 1
        while lookahead < structuralLines.count,
            isTitlePageContinuation(structuralLines[lookahead])
        {
            kinds[lookahead] = .titlePageValue
            touchedLineIndices.append(lookahead)
            values.append(
                originalLines[lookahead].trimmingCharacters(in: .whitespaces)
            )
            lookahead += 1
        }

        entries.append(.init(key: match.key, values: values))
        cursor = lookahead
    }

    // Avoid treating screenplay content like "CUT TO:" at file start as title page.
    // We only accept title page when at least one entry contains a value.
    if !entries.isEmpty && entries.allSatisfy({ $0.values.isEmpty }) {
        for lineIndex in touchedLineIndices {
            kinds[lineIndex] = .action
        }
        index = startIndex
        return []
    }

    index = cursor
    while index < blankLineMap.count, blankLineMap[index] {
        index += 1
    }
    return entries
}

private func titlePageKeyAndInlineValue(from line: String) -> (
    key: String, inlineValue: String?
)? {
    let trimmed = line.trimmingCharacters(in: .whitespaces)
    guard let colon = trimmed.firstIndex(of: ":") else { return nil }
    let key = String(trimmed[..<colon]).trimmingCharacters(in: .whitespaces)
    guard !key.isEmpty else { return nil }

    let valueStart = trimmed.index(after: colon)
    let value = String(trimmed[valueStart...]).trimmingCharacters(
        in: .whitespaces
    )
    return (key: key, inlineValue: value.isEmpty ? nil : value)
}

private func isTitlePageContinuation(_ line: String) -> Bool {
    guard !line.isEmpty else { return false }
    if line.hasPrefix("\t") { return true }
    return line.prefix { $0 == " " }.count >= 3
}

private func parseSection(_ line: String) -> String? {
    guard line.hasPrefix("#") else { return nil }
    return String(line.drop { $0 == "#" }).trimmingCharacters(in: .whitespaces)
}

private func parseSynopsis(_ line: String) -> String? {
    guard line.hasPrefix("="), !isPageBreak(line) else { return nil }
    return String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
}

private func isPageBreak(_ line: String) -> Bool {
    let compact = line.replacingOccurrences(of: " ", with: "")
    return compact.count >= 3 && compact.allSatisfy { $0 == "=" }
}

private func parseForcedSceneHeading(_ line: String) -> String? {
    guard line.hasPrefix(".") else { return nil }
    guard line.count > 1 else { return nil }
    let second = line[line.index(after: line.startIndex)]
    guard second.isLetter || second.isNumber else { return nil }
    return String(line.dropFirst())
}

private let sceneHeadingPrefixes = [
    "INT", "EXT", "EST", "INT./EXT", "INT/EXT", "I/E",
]

private func isAutomaticSceneHeading(_ line: String, context: ParseContext)
    -> Bool
{
    guard context.previousIsBlank, context.nextIsBlank else { return false }
    guard !line.hasPrefix("!") else { return false }

    let upper = line.uppercased()
    for prefix in sceneHeadingPrefixes {
        if upper == prefix { return true }
        if upper.hasPrefix(prefix + ".") || upper.hasPrefix(prefix + " ") {
            return true
        }
    }
    return false
}

private func parseTransition(
    rawLine: String,
    normalizedLine line: String,
    context: ParseContext
) -> String? {
    if line.hasPrefix(">"), parseCentered(line) != nil {
        return nil
    }

    if line.hasPrefix(">") {
        return String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
    }

    guard context.previousIsBlank, context.nextIsBlank else { return nil }
    guard !rawLine.hasSuffix(" "), !rawLine.hasSuffix("\t") else { return nil }
    guard line.hasSuffix("TO:") else { return nil }
    guard isUppercaseLike(line) else { return nil }
    return line
}

private func parseCentered(_ line: String) -> String? {
    guard line.hasPrefix(">"), line.hasSuffix("<"), line.count >= 3 else {
        return nil
    }
    return String(line.dropFirst().dropLast()).trimmingCharacters(
        in: .whitespaces
    )
}

private func parseLyric(_ line: String) -> String? {
    guard line.hasPrefix("~"), line.count >= 2 else { return nil }
    return String(line.dropFirst())
}

private func parseCharacterCue(_ line: String, context: ParseContext)
    -> CharacterCue?
{
    guard context.previousIsBlank, !context.nextIsBlank else { return nil }

    var value = line
    let forced = value.hasPrefix("@")
    if forced {
        value = String(value.dropFirst())
    }

    if value.hasSuffix("^") {
        value = String(value.dropLast()).trimmingCharacters(in: .whitespaces)
    }

    guard !value.isEmpty else { return nil }
    guard value.contains(where: \.isLetter) else { return nil }

    if forced || isUppercaseLike(value) {
        return CharacterCue(name: value)
    }
    return nil
}

private func lineStartOffsets(for lines: [String]) -> [Int] {
    var result: [Int] = []
    result.reserveCapacity(lines.count)

    var offset = 0
    for (index, line) in lines.enumerated() {
        result.append(offset)
        offset += line.utf16.count
        if index < lines.count - 1 {
            offset += 1
        }
    }
    return result
}

private func normalizedLineForElement(_ line: String) -> String {
    line.trimmingCharacters(in: .whitespaces)
}

private func isBlankLine(_ line: String) -> Bool {
    line.allSatisfy { $0 == " " || $0 == "\t" }
}

private func isUppercaseLike(_ value: String) -> Bool {
    var sawLetter = false
    for scalar in value.unicodeScalars {
        if CharacterSet.letters.contains(scalar) {
            sawLetter = true
            let asString = String(scalar)
            if asString != asString.uppercased() {
                return false
            }
        }
    }
    return sawLetter
}

private func highlightKind(for lineKind: FountainLineKind)
    -> FountainHighlightKind?
{
    switch lineKind {
    case .titlePageKey: return .titlePageKey
    case .titlePageValue: return .titlePageValue
    case .sceneHeading: return .sceneHeading
    case .action: return .action
    case .characterCue: return .characterCue
    case .dialogue: return .dialogue
    case .parenthetical: return .parenthetical
    case .transition: return .transition
    case .centered: return .centered
    case .lyric: return .lyric
    case .section: return .section
    case .synopsis: return .synopsis
    case .pageBreak: return .pageBreak
    case .empty: return nil
    }
}
