import Foundation

func parseSection(_ line: String) -> String? {
    guard line.hasPrefix("#") else { return nil }
    return String(line.drop { $0 == "#" }).trimmingCharacters(in: .whitespaces)
}

func parseSynopsis(_ line: String) -> String? {
    guard line.hasPrefix("="), !isPageBreak(line) else { return nil }
    return String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
}

func isPageBreak(_ line: String) -> Bool {
    let trimmed = line.trimmingCharacters(in: .whitespaces)
    return trimmed.count >= 3 && trimmed.allSatisfy { $0 == "=" }
}

func parseForcedSceneHeading(_ line: String) -> String? {
    guard line.hasPrefix(".") else { return nil }
    guard line.count > 1 else { return nil }
    let second = line[line.index(after: line.startIndex)]
    guard second.isLetter || second.isNumber else { return nil }
    return String(line.dropFirst())
}

private let sceneHeadingPrefixes = [
    "INT", "EXT", "EST", "INT./EXT", "INT/EXT", "I/E",
]

func isAutomaticSceneHeading(_ line: String, context: ParseContext)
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

func parseTransition(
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

func parseCentered(_ line: String) -> String? {
    guard line.hasPrefix(">"), line.hasSuffix("<"), line.count >= 3 else {
        return nil
    }
    return String(line.dropFirst().dropLast()).trimmingCharacters(
        in: .whitespaces
    )
}

func parseLyric(_ line: String) -> String? {
    guard line.hasPrefix("~"), line.count >= 2 else { return nil }
    return String(line.dropFirst())
}

func parseCharacterCue(_ line: String, context: ParseContext)
    -> CharacterCue?
{
    guard context.previousIsBlank, !context.nextIsBlank else { return nil }

    var value = line
    let forced = value.hasPrefix("@")
    if forced {
        value = String(value.dropFirst())
    }

    let isDualDialogue = value.hasSuffix("^")
    if value.hasSuffix("^") {
        value = String(value.dropLast()).trimmingCharacters(in: .whitespaces)
    }

    guard !value.isEmpty else { return nil }
    guard value.contains(where: \.isLetter) else { return nil }

    if forced || isUppercaseLike(characterNameWithoutExtensions(value)) {
        return CharacterCue(name: value, isDualDialogue: isDualDialogue)
    }
    return nil
}

private func characterNameWithoutExtensions(_ value: String) -> String {
    var result = ""
    var depth = 0
    for char in value {
        if char == "(" {
            depth += 1
            continue
        }
        if char == ")" {
            depth = max(0, depth - 1)
            continue
        }
        if depth == 0 {
            result.append(char)
        }
    }
    return result.trimmingCharacters(in: .whitespaces)
}

func isIntentionalDialogueBlank(_ line: String) -> Bool {
    guard !line.isEmpty else { return false }
    guard line.allSatisfy({ $0 == " " || $0 == "\t" }) else { return false }
    let width = line.reduce(0) { result, char in
        result + (char == "\t" ? 4 : 1)
    }
    return width >= 2
}

func lineMetadata(
    for line: String,
    structuralLine: String,
    kind: FountainLineKind,
    cue: CharacterCue?
) -> (
    displayText: String,
    sceneNumber: String?,
    sectionDepth: Int?,
    isDualDialogue: Bool
) {
    let normalized = normalizedLineForElement(structuralLine)
    let displayText: String
    var sceneNumber: String?
    var sectionDepth: Int?
    var isDualDialogue = false

    switch kind {
    case .sceneHeading:
        let heading = parseForcedSceneHeading(normalized) ?? normalized
        let scene = splitSceneNumber(from: heading)
        displayText = scene.text
        sceneNumber = scene.number

    case .action:
        displayText = expandTabs(removeLeadingMarker("!", from: line))

    case .characterCue:
        if let cue {
            displayText = cue.name
            isDualDialogue = cue.isDualDialogue
        } else {
            displayText = normalized
        }

    case .transition:
        displayText =
            parseTransition(
                rawLine: line,
                normalizedLine: normalized,
                context: .init(blankLineMap: [], dialogueBlankMap: [], index: 0)
            ) ?? normalized

    case .centered:
        displayText = parseCentered(normalized) ?? normalized

    case .lyric:
        displayText = parseLyric(normalized) ?? normalized

    case .section:
        displayText = parseSection(normalized) ?? normalized
        sectionDepth = normalized.prefix { $0 == "#" }.count

    case .synopsis:
        displayText = parseSynopsis(normalized) ?? normalized

    case .pageBreak:
        displayText = ""

    case .titlePageKey, .titlePageValue, .dialogue, .parenthetical, .empty:
        displayText = normalized
    }

    return (displayText, sceneNumber, sectionDepth, isDualDialogue)
}

private func removeLeadingMarker(_ marker: Character, from line: String)
    -> String
{
    guard let firstContent = line.firstIndex(where: { $0 != " " && $0 != "\t" }),
        line[firstContent] == marker
    else {
        return line
    }
    var result = line
    result.remove(at: firstContent)
    return result
}

private func expandTabs(_ line: String) -> String {
    line.replacingOccurrences(of: "\t", with: "    ")
}

private func splitSceneNumber(from heading: String) -> (
    text: String, number: String?
) {
    let trimmed = heading.trimmingCharacters(in: .whitespaces)
    guard trimmed.hasSuffix("#") else { return (trimmed, nil) }
    let beforeEnd = trimmed.index(before: trimmed.endIndex)
    guard
        let start = trimmed[..<beforeEnd].lastIndex(of: "#"),
        start < beforeEnd
    else {
        return (trimmed, nil)
    }

    let numberStart = trimmed.index(after: start)
    let number = String(trimmed[numberStart..<beforeEnd])
    guard !number.isEmpty, isValidSceneNumber(number) else {
        return (trimmed, nil)
    }

    let text = String(trimmed[..<start]).trimmingCharacters(in: .whitespaces)
    return (text, number)
}

private func isValidSceneNumber(_ value: String) -> Bool {
    value.unicodeScalars.allSatisfy { scalar in
        CharacterSet.alphanumerics.contains(scalar)
            || scalar == "-"
            || scalar == "."
    }
}

func lineStartOffsets(for lines: [String]) -> [Int] {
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

func normalizedLineForElement(_ line: String) -> String {
    line.trimmingCharacters(in: .whitespaces)
}

func isBlankLine(_ line: String) -> Bool {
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
