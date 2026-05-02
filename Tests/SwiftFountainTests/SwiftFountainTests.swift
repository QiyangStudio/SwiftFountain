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
        ## Sequence 1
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
    #expect(line(in: document, for: "# Act 1")?.sectionDepth == 1)
    #expect(lineKind(in: document, equals: .section, for: "## Sequence 1"))
    #expect(line(in: document, for: "## Sequence 1")?.sectionDepth == 2)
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

@Test func unclosedBoneyardIsExcludedFromStructuralParsing() {
    let parser = FountainParser()
    let input = """
        /*
        INT. HIDDEN ROOM - NIGHT
        """

    let document = parser.parse(input)

    #expect(lineKind(in: document, equals: .empty, for: "/*"))
    #expect(lineKind(in: document, equals: .empty, for: "INT. HIDDEN ROOM - NIGHT"))
    #expect(document.highlights.contains { $0.kind == .boneyard })
}

@Test func ordersBroadHighlightsBeforeNestedHighlights() {
    let parser = FountainParser()
    let input = """
        [[opening note]] Action starts here
        """

    let document = parser.parse(input)
    let highlightsAtStart = document.highlights.filter {
        $0.range.location == 0
    }

    #expect(highlightsAtStart.count == 2)
    #expect(highlightsAtStart.map(\.kind) == [.action, .note])
    #expect(highlightsAtStart[0].range.length > highlightsAtStart[1].range.length)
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

@Test func exposesSceneNumbersAndDisplayTextWithoutControlMarkers() {
    let parser = FountainParser()
    let input = """
        .SNIPER SCOPE POV #A-1.#

        !SCANNING THE AISLES

        @McCLANE^
        Yippee ki-yay.

        > Burn to White.
        > THE END <
        ~Singing line
        """

    let document = parser.parse(input)

    let heading = line(in: document, for: ".SNIPER SCOPE POV #A-1.#")
    #expect(heading?.kind == .sceneHeading)
    #expect(heading?.displayText == "SNIPER SCOPE POV")
    #expect(heading?.sceneNumber == "A-1.")

    #expect(
        line(in: document, for: "!SCANNING THE AISLES")?.displayText
            == "SCANNING THE AISLES"
    )

    let character = line(in: document, for: "@McCLANE^")
    #expect(character?.kind == .characterCue)
    #expect(character?.displayText == "McCLANE")
    #expect(character?.isDualDialogue == true)

    #expect(line(in: document, for: "> Burn to White.")?.displayText == "Burn to White.")
    #expect(line(in: document, for: "> THE END <")?.displayText == "THE END")
    #expect(line(in: document, for: "~Singing line")?.displayText == "Singing line")
}

@Test func supportsCharacterExtensionsAndIntentionalDialogueWhitespace() {
    let parser = FountainParser()
    let input = [
        "HANS (on the radio)",
        "First line.",
        "  ",
        "Still dialogue.",
    ].joined(separator: "\n")

    let document = parser.parse(input)

    #expect(lineKind(in: document, equals: .characterCue, for: "HANS (on the radio)"))
    #expect(lineKind(in: document, equals: .dialogue, for: "First line."))
    #expect(lineKind(in: document, equals: .dialogue, for: "  "))
    #expect(lineKind(in: document, equals: .dialogue, for: "Still dialogue."))
}

@Test func parsesFountainEmphasisWithoutCrossingLinesOrEscapes() {
    let parser = FountainParser()
    let input = """
        *italic* **bold** ***bold italic*** _underline_
        _Steel sees the *Leupold* scope_.
        He dialed *69 and then *23.
        Steel enters **\\*9765\\***.
        This *does not
        cross lines*.
        """

    let document = parser.parse(input)
    let styles = document.inlineStyles

    #expect(styleTexts(.italic, in: document, styles: styles).contains("italic"))
    #expect(styleTexts(.bold, in: document, styles: styles).contains("bold"))
    #expect(styleTexts(.boldItalic, in: document, styles: styles).contains("bold italic"))
    #expect(styleTexts(.underline, in: document, styles: styles).contains("underline"))
    #expect(styleTexts(.underline, in: document, styles: styles).contains("Steel sees the *Leupold* scope"))
    #expect(styleTexts(.italic, in: document, styles: styles).contains("Leupold"))
    #expect(!styleTexts(.italic, in: document, styles: styles).contains("69 and then "))
    #expect(!styleTexts(.italic, in: document, styles: styles).contains("9765"))
    #expect(!styleTexts(.italic, in: document, styles: styles).contains("does not\ncross lines"))
}

@Test func doesNotParseInlineStylesInsideNotesOrBoneyards() {
    let parser = FountainParser()
    let input = """
        [[*note*]]
        /* **boneyard** */
        Action with _style_.
        """

    let document = parser.parse(input)
    #expect(document.inlineStyles.count == 1)
    #expect(styleTexts(.underline, in: document, styles: document.inlineStyles) == ["style"])
}

@Test func normalizesLineEndingsAndPreservesUtf16Ranges() {
    let parser = FountainParser()
    let document = parser.parse("INT. LAB - DAY\r\nRocket 🚀 lands.\rCUT TO:")

    #expect(document.source == "INT. LAB - DAY\nRocket 🚀 lands.\nCUT TO:")
    #expect(document.lines.map(\.text) == [
        "INT. LAB - DAY",
        "Rocket 🚀 lands.",
        "CUT TO:",
    ])
    #expect(text(in: document.source, range: document.lines[1].range) == "Rocket 🚀 lands.")
    #expect(document.lines[2].range.location == document.lines[1].range.upperBound + 1)
}

@Test func parsesEmptyAndTrailingBlankDocuments() {
    let parser = FountainParser()

    let emptyDocument = parser.parse("")
    #expect(emptyDocument.lines.count == 1)
    #expect(emptyDocument.lines[0].kind == .empty)
    #expect(emptyDocument.lines[0].range.length == 0)
    #expect(emptyDocument.highlights.isEmpty)

    let trailingBlankDocument = parser.parse("Action\n")
    #expect(trailingBlankDocument.lines.map(\.text) == ["Action", ""])
    #expect(trailingBlankDocument.lines.map(\.kind) == [.action, .empty])
}

@Test func supportsAllAutomaticSceneHeadingPrefixes() {
    let parser = FountainParser()
    let input = [
        "INT. HOUSE - DAY",
        "",
        "EXT. STREET - NIGHT",
        "",
        "EST SPACE STATION",
        "",
        "INT./EXT. CAR - MOVING",
        "",
        "INT/EXT WAREHOUSE",
        "",
        "I/E. VAN - NIGHT",
    ].joined(separator: "\n")

    let document = parser.parse(input)

    for scene in document.lines.filter({ !$0.text.isEmpty }) {
        #expect(scene.kind == .sceneHeading)
    }
}

@Test func sceneHeadingsRequireBlankLineContextUnlessForced() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "Action first.",
            "INT. HOUSE - DAY",
            "Continues.",
            "",
            ".INT. FORCED WITHOUT CONTEXT #9#",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: "INT. HOUSE - DAY")?.kind == .action)
    let forced = line(in: document, for: ".INT. FORCED WITHOUT CONTEXT #9#")
    #expect(forced?.kind == .sceneHeading)
    #expect(forced?.displayText == "INT. FORCED WITHOUT CONTEXT")
    #expect(forced?.sceneNumber == "9")
}

@Test func rejectsInvalidSceneNumbersAsPlainHeadingText() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "INT. LAB - DAY #12",
            "",
            "INT. HALL - NIGHT ##",
            "",
            "EXT. FIELD - DAY #A 1#",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: "INT. LAB - DAY #12")?.sceneNumber == nil)
    #expect(line(in: document, for: "INT. LAB - DAY #12")?.displayText == "INT. LAB - DAY #12")
    #expect(line(in: document, for: "INT. HALL - NIGHT ##")?.sceneNumber == nil)
    #expect(line(in: document, for: "EXT. FIELD - DAY #A 1#")?.sceneNumber == nil)
}

@Test func titlePageSupportsTabContinuationsAndEmptyInlineValues() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "Title:",
            "\tThe Great Escape",
            "Contact:",
            "   123 Main Street",
            "",
            "INT. OFFICE - DAY",
        ].joined(separator: "\n")
    )

    #expect(document.titlePage == [
        .init(key: "Title", values: ["The Great Escape"]),
        .init(key: "Contact", values: ["123 Main Street"]),
    ])
    #expect(line(in: document, for: "\tThe Great Escape")?.kind == .titlePageValue)
    #expect(line(in: document, for: "INT. OFFICE - DAY")?.kind == .sceneHeading)
}

@Test func titlePageParsingStopsBeforeScreenplayContent() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "Title: Demo",
            "CUT TO:",
            "",
            "INT. ROOM - DAY",
        ].joined(separator: "\n")
    )

    #expect(document.titlePage == [.init(key: "Title", values: ["Demo"])])
    #expect(line(in: document, for: "CUT TO:")?.kind == .action)
}

@Test func transitionRulesDistinguishForcedCenteredAndEscapedCases() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            ">SMASH CUT TO:",
            "",
            "> THE END <",
            "",
            "MATCH CUT TO:\t",
            "",
            "MATCH CUT TO:",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: ">SMASH CUT TO:")?.kind == .transition)
    #expect(line(in: document, for: ">SMASH CUT TO:")?.displayText == "SMASH CUT TO:")
    #expect(line(in: document, for: "> THE END <")?.kind == .centered)
    #expect(line(in: document, for: "MATCH CUT TO:\t")?.kind == .action)
    #expect(line(in: document, for: "MATCH CUT TO:")?.kind == .transition)
}

@Test func forcedCharacterCuesAllowMixedCaseAndDualDialogueSpacing() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "@McClane",
            "Welcome to the party.",
            "",
            "BRICK ^",
            "Screw retirement.",
            "",
            "HANS (quietly)",
            "Shoot the glass.",
        ].joined(separator: "\n")
    )

    let forced = line(in: document, for: "@McClane")
    #expect(forced?.kind == .characterCue)
    #expect(forced?.displayText == "McClane")

    let dual = line(in: document, for: "BRICK ^")
    #expect(dual?.kind == .characterCue)
    #expect(dual?.displayText == "BRICK")
    #expect(dual?.isDualDialogue == true)

    #expect(line(in: document, for: "HANS (quietly)")?.kind == .characterCue)
}

@Test func characterCuesRequireDialogueAfterThem() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "ALICE",
            "",
            "BOB",
            "Hello.",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: "ALICE")?.kind == .action)
    #expect(line(in: document, for: "BOB")?.kind == .characterCue)
}

@Test func parentheticalOnlyAppliesInsideDialogueBlocks() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "(standalone action)",
            "",
            "ALICE",
            "(under breath)",
            "Go.",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: "(standalone action)")?.kind == .action)
    #expect(line(in: document, for: "(under breath)")?.kind == .parenthetical)
}

@Test func boneyardsAndNotesHandleMultilineAdjacentAndUnclosedForms() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "Action [[one]][[two]] line",
            "/* hidden",
            "INT. GHOST - NIGHT",
            "*/",
            "Visible.",
            "/* unclosed",
            "CUT TO:",
        ].joined(separator: "\n")
    )

    #expect(document.notes == ["one", "two"])
    #expect(document.highlights.filter { $0.kind == .note }.count == 2)
    #expect(document.highlights.filter { $0.kind == .boneyard }.count == 2)
    #expect(line(in: document, for: "INT. GHOST - NIGHT")?.kind == .empty)
    #expect(line(in: document, for: "CUT TO:")?.kind == .empty)
}

@Test func unclosedNoteContinuesWhenThereIsNoDoubleBlankLine() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "Action [[unterminated note",
            "still note",
            "INT. HOUSE - NIGHT",
        ].joined(separator: "\n")
    )

    #expect(document.notes.isEmpty)
    #expect(line(in: document, for: "still note")?.kind == .action)
    #expect(line(in: document, for: "INT. HOUSE - NIGHT")?.kind == .action)
}

@Test func emphasisIgnoresWhitespaceDelimitedUnmatchedAndEscapedMarkers() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "* valid *",
            "*valid*",
            "**valid bold** and _valid underline_",
            "\\*escaped\\*",
            "This **never closes",
            "This _ never opens_",
        ].joined(separator: "\n")
    )

    #expect(styleTexts(.italic, in: document).contains("valid"))
    #expect(!styleTexts(.italic, in: document).contains(" valid "))
    #expect(styleTexts(.bold, in: document) == ["valid bold"])
    #expect(styleTexts(.underline, in: document) == ["valid underline"])
    #expect(!styleTexts(.italic, in: document).contains("escaped"))
}

@Test func pageBreakRequiresOnlyEqualsAfterTrimming() {
    let parser = FountainParser()
    let document = parser.parse(
        [
            "===",
            " = = = ",
            "====",
            "==",
        ].joined(separator: "\n")
    )

    #expect(line(in: document, for: "===")?.kind == .pageBreak)
    #expect(line(in: document, for: " = = = ")?.kind == .synopsis)
    #expect(line(in: document, for: "====")?.kind == .pageBreak)
    #expect(line(in: document, for: "==")?.kind == .synopsis)
}

private func lineKind(
    in document: FountainDocument,
    equals expected: FountainLineKind,
    for text: String
) -> Bool {
    document.lines.contains { $0.text == text && $0.kind == expected }
}

private func line(in document: FountainDocument, for text: String) -> FountainLine? {
    document.lines.first { $0.text == text }
}

private func styleTexts(
    _ kind: FountainInlineStyleKind,
    in document: FountainDocument,
    styles: [FountainInlineStyle]? = nil
) -> [String] {
    (styles ?? document.inlineStyles).filter { $0.kind == kind }.map {
        text(in: document.source, range: $0.range)
    }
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
