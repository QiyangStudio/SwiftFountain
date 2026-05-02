import Foundation

func parseInlineStyles(
    lineStarts: [Int],
    lines: [String],
    structuralLines: [String]
) -> [FountainInlineStyle] {
    var styles: [FountainInlineStyle] = []
    styles.reserveCapacity(lines.count)

    for index in lines.indices {
        guard index < structuralLines.count else { continue }
        styles.append(
            contentsOf: parseInlineStyles(
                originalLine: lines[index],
                structuralLine: structuralLines[index],
                lineStart: lineStarts[index]
            )
        )
    }

    return styles.sorted { lhs, rhs in
        if lhs.range.location == rhs.range.location {
            return lhs.range.length > rhs.range.length
        }
        return lhs.range.location < rhs.range.location
    }
}

private func parseInlineStyles(
    originalLine: String,
    structuralLine: String,
    lineStart: Int
) -> [FountainInlineStyle] {
    guard !structuralLine.isEmpty else { return [] }

    var consumedMarkers: [Range<String.Index>] = []
    var styles: [FountainInlineStyle] = []

    // Parse longer asterisk delimiters first so `***bold italic***` is not
    // consumed as nested `**bold**` or `*italic*` spans.
    styles.append(
        contentsOf: parseDelimitedInlineStyles(
            in: originalLine,
            structuralLine: structuralLine,
            delimiter: "***",
            kind: .boldItalic,
            lineStart: lineStart,
            consumedMarkers: &consumedMarkers
        )
    )
    styles.append(
        contentsOf: parseDelimitedInlineStyles(
            in: originalLine,
            structuralLine: structuralLine,
            delimiter: "**",
            kind: .bold,
            lineStart: lineStart,
            consumedMarkers: &consumedMarkers
        )
    )
    styles.append(
        contentsOf: parseDelimitedInlineStyles(
            in: originalLine,
            structuralLine: structuralLine,
            delimiter: "*",
            kind: .italic,
            lineStart: lineStart,
            consumedMarkers: &consumedMarkers
        )
    )
    styles.append(
        contentsOf: parseDelimitedInlineStyles(
            in: originalLine,
            structuralLine: structuralLine,
            delimiter: "_",
            kind: .underline,
            lineStart: lineStart,
            consumedMarkers: &consumedMarkers
        )
    )

    return styles
}

private func parseDelimitedInlineStyles(
    in originalLine: String,
    structuralLine: String,
    delimiter: String,
    kind: FountainInlineStyleKind,
    lineStart: Int,
    consumedMarkers: inout [Range<String.Index>]
) -> [FountainInlineStyle] {
    var styles: [FountainInlineStyle] = []
    var searchStart = structuralLine.startIndex

    while searchStart < structuralLine.endIndex,
        let opener = findDelimiter(
            delimiter,
            in: structuralLine,
            from: searchStart,
            consumedMarkers: consumedMarkers,
            role: .opener
        )
    {
        let openerEnd = structuralLine.index(
            opener,
            offsetBy: delimiter.count
        )
        guard
            let closer = findDelimiter(
                delimiter,
                in: structuralLine,
                from: openerEnd,
                consumedMarkers: consumedMarkers,
                role: .closer
            )
        else {
            searchStart = openerEnd
            continue
        }

        guard openerEnd < closer else {
            searchStart = openerEnd
            continue
        }

        let closerEnd = structuralLine.index(
            closer,
            offsetBy: delimiter.count
        )
        let contentStartOffset = structuralLine.utf16.distance(
            from: structuralLine.utf16.startIndex,
            to: openerEnd.samePosition(in: structuralLine.utf16)!
        )
        let contentEndOffset = structuralLine.utf16.distance(
            from: structuralLine.utf16.startIndex,
            to: closer.samePosition(in: structuralLine.utf16)!
        )

        if let originalContentRange = rangeInOriginalLine(
            originalLine,
            startOffset: contentStartOffset,
            endOffset: contentEndOffset
        ) {
            let location = lineStart
                + originalLine.utf16.distance(
                    from: originalLine.utf16.startIndex,
                    to: originalContentRange.lowerBound.samePosition(
                        in: originalLine.utf16
                    )!
                )
            let length = originalLine.utf16.distance(
                from: originalContentRange.lowerBound.samePosition(
                    in: originalLine.utf16
                )!,
                to: originalContentRange.upperBound.samePosition(
                    in: originalLine.utf16
                )!
            )
            styles.append(
                .init(kind: kind, range: .init(location: location, length: length))
            )
        }

        consumedMarkers.append(opener..<openerEnd)
        consumedMarkers.append(closer..<closerEnd)
        searchStart = closerEnd
    }

    return styles
}

private enum DelimiterRole {
    case opener
    case closer
}

private func findDelimiter(
    _ delimiter: String,
    in line: String,
    from start: String.Index,
    consumedMarkers: [Range<String.Index>],
    role: DelimiterRole
) -> String.Index? {
    var cursor = start
    while cursor < line.endIndex {
        guard line[cursor...].hasPrefix(delimiter) else {
            cursor = line.index(after: cursor)
            continue
        }

        let end = line.index(cursor, offsetBy: delimiter.count)
        let markerRange = cursor..<end
        if consumedMarkers.contains(where: { $0.overlaps(markerRange) })
            || isEscapedDelimiter(at: cursor, in: line)
        {
            cursor = line.index(after: cursor)
            continue
        }

        switch role {
        case .opener:
            if end < line.endIndex, !line[end].isWhitespace {
                return cursor
            }
        case .closer:
            if cursor > line.startIndex {
                let previous = line.index(before: cursor)
                if !line[previous].isWhitespace {
                    return cursor
                }
            }
        }

        cursor = line.index(after: cursor)
    }
    return nil
}

private func isEscapedDelimiter(at index: String.Index, in line: String) -> Bool {
    var cursor = index
    var slashCount = 0
    while cursor > line.startIndex {
        let previous = line.index(before: cursor)
        guard line[previous] == "\\" else { break }
        slashCount += 1
        cursor = previous
    }
    return slashCount % 2 == 1
}

private func rangeInOriginalLine(
    _ line: String,
    startOffset: Int,
    endOffset: Int
) -> Range<String.Index>? {
    let utf16 = line.utf16
    guard startOffset <= endOffset, endOffset <= utf16.count else {
        return nil
    }
    let start16 = utf16.index(utf16.startIndex, offsetBy: startOffset)
    let end16 = utf16.index(utf16.startIndex, offsetBy: endOffset)
    guard
        let start = String.Index(start16, within: line),
        let end = String.Index(end16, within: line)
    else {
        return nil
    }
    return start..<end
}
