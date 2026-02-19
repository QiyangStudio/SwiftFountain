import Testing

@testable import SwiftFountain

@Test func classifiesCoreLineKindsForHighlighting() {
    let parser = FountainParser()
    let input = """
        Title: Demo Script
        Credit: Written by
           Qiyang Wang

        INT. OFFICE - DAY #12#

        ALICE
        (whispering)
        Keep it quiet.

        > CUT TO:

        # Act 1
        = Opening tone
        ===
        """

    let document = parser.parse(input)

    #expect(document.titlePage.count == 2)
    #expect(document.titlePage[0].key == "Title")
    #expect(document.titlePage[0].values == ["Demo Script"])
    #expect(document.titlePage[1].values == ["Written by", "Qiyang Wang"])

    #expect(lineKind(in: document, equals: .titlePageKey, for: "Title: Demo Script"))
    #expect(lineKind(in: document, equals: .titlePageKey, for: "Credit: Written by"))
    #expect(lineKind(in: document, equals: .titlePageValue, for: "   Qiyang Wang"))
    #expect(lineKind(in: document, equals: .sceneHeading, for: "INT. OFFICE - DAY #12#"))
    #expect(lineKind(in: document, equals: .characterCue, for: "ALICE"))
    #expect(lineKind(in: document, equals: .parenthetical, for: "(whispering)"))
    #expect(lineKind(in: document, equals: .dialogue, for: "Keep it quiet."))
    #expect(lineKind(in: document, equals: .transition, for: "> CUT TO:"))
    #expect(lineKind(in: document, equals: .section, for: "# Act 1"))
    #expect(lineKind(in: document, equals: .synopsis, for: "= Opening tone"))
    #expect(lineKind(in: document, equals: .pageBreak, for: "==="))
}

@Test func emitsNoteAndBoneyardHighlightsWithNotesPayload() {
    let parser = FountainParser()
    let input = """
        [[visible note]]
        INT. HOUSE - NIGHT
        /* this should
        disappear */
        Action line [[inline note]]
        """

    let document = parser.parse(input)
    #expect(document.notes == ["visible note", "inline note"])

    let noteHighlights = document.highlights.filter { $0.kind == .note }
    let boneyardHighlights = document.highlights.filter { $0.kind == .boneyard }
    #expect(noteHighlights.count == 2)
    #expect(boneyardHighlights.count == 1)

    #expect(
        noteHighlights.contains {
            text(in: document.source, range: $0.range) == "[[visible note]]"
        }
    )
    #expect(
        noteHighlights.contains {
            text(in: document.source, range: $0.range) == "[[inline note]]"
        }
    )
}

@Test func supportsForcedSyntaxAndTransitionEscaping() {
    let parser = FountainParser()
    let input = """
        !INT. THIS IS ACTION NOT A HEADING

        .INT. REAL HEADING

        @McCLANE^
        Yippee ki-yay.

        >THE END<
        ~Singing line

        CUT TO: 
        """

    let document = parser.parse(input)

    #expect(lineKind(in: document, equals: .action, for: "!INT. THIS IS ACTION NOT A HEADING"))
    #expect(lineKind(in: document, equals: .sceneHeading, for: ".INT. REAL HEADING"))
    #expect(lineKind(in: document, equals: .characterCue, for: "@McCLANE^"))
    #expect(lineKind(in: document, equals: .dialogue, for: "Yippee ki-yay."))
    #expect(lineKind(in: document, equals: .centered, for: ">THE END<"))
    #expect(lineKind(in: document, equals: .lyric, for: "~Singing line"))
    #expect(lineKind(in: document, equals: .action, for: "CUT TO: "))
}

@Test func unclosedNoteStopsAtDoubleBlankLine() {
    let parser = FountainParser()
    let input = """
        Action [[unterminated note

        INT. HOUSE - NIGHT
        """

    let document = parser.parse(input)
    #expect(document.notes.isEmpty)
    #expect(lineKind(in: document, equals: .action, for: "Action [[unterminated note"))
    #expect(lineKind(in: document, equals: .sceneHeading, for: "INT. HOUSE - NIGHT"))
}

@Test func doesNotTreatTransitionAtTopAsTitlePage() {
    let parser = FountainParser()
    let input = """
        CUT TO:
        """

    let document = parser.parse(input)
    #expect(document.titlePage.isEmpty)
    #expect(lineKind(in: document, equals: .transition, for: "CUT TO:"))
}

private func lineKind(
    in document: FountainDocument,
    equals expected: FountainLineKind,
    for text: String
) -> Bool {
    document.lines.contains { $0.text == text && $0.kind == expected }
}

private func text(in source: String, range: SourceRange) -> String {
    let utf16 = source.utf16
    let start = utf16.index(utf16.startIndex, offsetBy: range.location)
    let end = utf16.index(start, offsetBy: range.length)
    guard let lower = String.Index(start, within: source),
        let upper = String.Index(end, within: source)
    else {
        return ""
    }
    return String(source[lower..<upper])
}
