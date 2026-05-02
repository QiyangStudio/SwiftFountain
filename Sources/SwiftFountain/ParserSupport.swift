import Foundation

struct ParseContext {
    var blankLineMap: [Bool]
    var dialogueBlankMap: [Bool]
    var index: Int

    var previousIsBlank: Bool {
        guard index > 0 else { return true }
        return blankLineMap[index - 1]
    }

    var nextIsBlank: Bool {
        guard index + 1 < blankLineMap.count else { return true }
        if index + 1 < dialogueBlankMap.count, dialogueBlankMap[index + 1] {
            return false
        }
        return blankLineMap[index + 1]
    }
}

struct CharacterCue {
    var name: String
    var isDualDialogue: Bool
}

func highlightKind(for lineKind: FountainLineKind)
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
