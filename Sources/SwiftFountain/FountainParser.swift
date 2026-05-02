import Foundation

/// A Fountain parser focused on editor, outline, and syntax-highlighting use cases.
public struct FountainParser: Sendable {
    /// Creates a parser instance.
    public init() {}

    /// Parses Fountain source into line models, highlight spans, inline styles,
    /// title-page metadata, and notes.
    ///
    /// The parser normalizes line endings to LF before computing all ranges.
    /// It does not render or export screenplay formats such as PDF, HTML, or FDX.
    public func parse(_ source: String) -> FountainDocument {
        let normalizedSource =
            source
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        // Remove notes and boneyards from the structural pass while preserving
        // line breaks and source offsets for the public ranges.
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
        let dialogueBlankMap = lines.map(isIntentionalDialogueBlank)
        var characterCues = Array<CharacterCue?>(
            repeating: nil,
            count: lines.count
        )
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
                dialogueBlankMap: dialogueBlankMap,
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

            if let cue = parseCharacterCue(normalizedLine, context: context) {
                kinds[parseIndex] = .characterCue
                characterCues[parseIndex] = cue
                parseIndex += 1
                while parseIndex < lines.count {
                    if blankLineMap[parseIndex] {
                        guard isIntentionalDialogueBlank(lines[parseIndex])
                        else {
                            break
                        }
                        kinds[parseIndex] = .dialogue
                        parseIndex += 1
                        continue
                    }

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
            let metadata = lineMetadata(
                for: lines[lineNumber],
                structuralLine: structuralLines[lineNumber],
                kind: kinds[lineNumber],
                cue: characterCues[lineNumber]
            )
            let line = FountainLine(
                lineNumber: lineNumber,
                text: lines[lineNumber],
                kind: kinds[lineNumber],
                range: range,
                displayText: metadata.displayText,
                sceneNumber: metadata.sceneNumber,
                sectionDepth: metadata.sectionDepth,
                isDualDialogue: metadata.isDualDialogue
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
                return lhs.range.length > rhs.range.length
            }
            return lhs.range.location < rhs.range.location
        }

        return FountainDocument(
            source: normalizedSource,
            lines: lineModels,
            highlights: highlights,
            inlineStyles: parseInlineStyles(
                lineStarts: lineStarts,
                lines: lines,
                structuralLines: structuralLines
            ),
            titlePage: titlePage,
            notes: sanitized.notes
        )
    }
}

