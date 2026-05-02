import Foundation

func parseTitlePage(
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

        var values = match.inlineValue.map { [$0] } ?? []
        var lookahead = cursor + 1
        while lookahead < structuralLines.count,
            isTitlePageContinuation(structuralLines[lookahead])
        {
            values.append(
                originalLines[lookahead].trimmingCharacters(in: .whitespaces)
            )
            lookahead += 1
        }

        if values.isEmpty {
            // Avoid consuming screenplay lines like `CUT TO:` as title-page
            // keys just because they contain a colon.
            if entries.isEmpty {
                return []
            }
            break
        }

        kinds[cursor] = .titlePageKey
        touchedLineIndices.append(cursor)
        for lineIndex in (cursor + 1)..<lookahead {
            kinds[lineIndex] = .titlePageValue
            touchedLineIndices.append(lineIndex)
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
