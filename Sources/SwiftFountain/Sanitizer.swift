import Foundation

struct SanitizedDocument {
    var cleanedSource: String
    var notes: [String]
    var noteRanges: [SourceRange]
    var boneyardRanges: [SourceRange]
}

private enum CaptureMode {
    case note
    case boneyard
}

func sanitizeForStructuralParsing(_ source: String) -> SanitizedDocument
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
                // Fountain notes are not allowed to swallow screenplay content
                // past a double blank line; boneyards are the multiline exception.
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
        if unresolved == .boneyard {
            // Boneyards may span to EOF, so keep highlighting the hidden range
            // and remove it from structural parsing.
            output.append(maskPreservingNewlines(captureBuffer))
            boneyardRanges.append(
                .init(location: captureStart, length: offset - captureStart)
            )
        } else {
            output.append(captureBuffer)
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
