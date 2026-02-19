#if canImport(SwiftUI)
    import SwiftUI

    private let defaultFountainDemoSource = """
        Title: Last Light
        Credit: Feature Screenplay
        Author: SwiftFountain Demo Team
        Source: Original Story
        Draft date: February 19, 2026
        Contact:
           hello@example.com
           +1 (555) 123-4567

        # Act 1
        = Dawn in Harbor City

        INT. CONTROL ROOM - PRE-DAWN #1#

        Rows of monitors glow in the dark. Rain needles the glass.
        A lone desk lamp flickers like a pulse.

        MIRA
        (quiet, focused)
        Power up channel seven.
        We only get one clean window.

        OWEN
        Copy that.

        > CUT TO:

        EXT. ROOFTOP - CONTINUOUS #2#

        Wind slams against a line of old satellite dishes.
        KAI clips into the rig and looks down twelve stories.

        KAI^
        (into comms)
        I have visual on the relay.
        Give me twenty seconds.

        MIRA^
        (V.O.)
        You have ten.
        Security just shifted.

        ~Hold your breath, hold the line,
        ~Wait for morning, steal the time.

        [[Camera should stay handheld through this sequence.]]

        >SMASH CUT TO:

        INT. STAIRWELL - MOMENTS LATER #3#

        Boots thunder down concrete steps.
        Emergency lights paint everything red.

        CAPTAIN REYES
        Lock every exit.
        Nobody leaves this building.

        !INT. THIS LINE LOOKS LIKE A HEADING BUT IS ACTION
        .INT. SERVER VAULT - SAME MOMENT #4#

        A steel door yawns open.
        Racks of humming hardware fill the room.

        KAI
        (under his breath)
        There you are.

        He slots in a tiny drive and watches progress climb.
        42%. 63%. 88%.

        ===

        # Act 2
        = The signal gets out

        INT. CONTROL ROOM - LATER #5#

        OWEN
        We got it.
        All of it.

        MIRA
        Then send it everywhere.

        > FADE OUT.

        /* Optional alt ending:
        EXT. SHORELINE - SUNRISE
        The team vanishes into the crowd.
        */
        """

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    public struct FountainHighlightTheme {
        public var titlePageKey: Color
        public var titlePageValue: Color
        public var sceneHeading: Color
        public var action: Color
        public var characterCue: Color
        public var dialogue: Color
        public var parenthetical: Color
        public var transition: Color
        public var centered: Color
        public var lyric: Color
        public var section: Color
        public var synopsis: Color
        public var pageBreak: Color
        public var note: Color
        public var boneyard: Color

        public init(
            titlePageKey: Color,
            titlePageValue: Color,
            sceneHeading: Color,
            action: Color,
            characterCue: Color,
            dialogue: Color,
            parenthetical: Color,
            transition: Color,
            centered: Color,
            lyric: Color,
            section: Color,
            synopsis: Color,
            pageBreak: Color,
            note: Color,
            boneyard: Color
        ) {
            self.titlePageKey = titlePageKey
            self.titlePageValue = titlePageValue
            self.sceneHeading = sceneHeading
            self.action = action
            self.characterCue = characterCue
            self.dialogue = dialogue
            self.parenthetical = parenthetical
            self.transition = transition
            self.centered = centered
            self.lyric = lyric
            self.section = section
            self.synopsis = synopsis
            self.pageBreak = pageBreak
            self.note = note
            self.boneyard = boneyard
        }

        public static var standard: FountainHighlightTheme {
            .init(
                titlePageKey: .indigo,
                titlePageValue: .secondary,
                sceneHeading: .blue,
                action: .primary,
                characterCue: .orange,
                dialogue: .primary,
                parenthetical: .mint,
                transition: .purple,
                centered: .brown,
                lyric: .green,
                section: .teal,
                synopsis: .cyan,
                pageBreak: .secondary,
                note: .pink,
                boneyard: .gray
            )
        }

        public func color(for kind: FountainHighlightKind) -> Color {
            switch kind {
            case .titlePageKey: return titlePageKey
            case .titlePageValue: return titlePageValue
            case .sceneHeading: return sceneHeading
            case .action: return action
            case .characterCue: return characterCue
            case .dialogue: return dialogue
            case .parenthetical: return parenthetical
            case .transition: return transition
            case .centered: return centered
            case .lyric: return lyric
            case .section: return section
            case .synopsis: return synopsis
            case .pageBreak: return pageBreak
            case .note: return note
            case .boneyard: return boneyard
            }
        }
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    public struct FountainHighlightDemoView: View {
        @State private var attributedSource: AttributedString
        @State private var isApplyingHighlights = false
        private let parser = FountainParser()
        private let theme: FountainHighlightTheme

        public init(theme: FountainHighlightTheme = .standard) {
            self.theme = theme
            _attributedSource = State(
                initialValue: AttributedString(defaultFountainDemoSource)
            )
        }

        public init(source: String, theme: FountainHighlightTheme = .standard) {
            self.theme = theme
            _attributedSource = State(initialValue: AttributedString(source))
        }

        public var body: some View {
            TextEditor(text: $attributedSource)
                .font(.system(.body, design: .monospaced))
                .frame(minHeight: 320)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.secondary.opacity(0.4), lineWidth: 1)
                )
                .padding()
                .onAppear {
                    applyHighlights(force: true)
                }
                .onChange(of: attributedSource) { _, _ in
                    applyHighlights(force: false)
                }
        }
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    extension FountainHighlightDemoView {
        fileprivate func applyHighlights(force: Bool) {
            guard !isApplyingHighlights else { return }

            let source = String(attributedSource.characters)
            let highlighted = makeHighlightedText(source)
            guard force || highlighted != attributedSource else { return }

            isApplyingHighlights = true
            attributedSource = highlighted
            isApplyingHighlights = false
        }

        fileprivate func makeHighlightedText(_ source: String)
            -> AttributedString
        {
            let document = parser.parse(source)
            var attributed = AttributedString(document.source)

            for highlight in document.highlights {
                guard
                    let range = attributedRange(
                        in: attributed,
                        source: document.source,
                        utf16Range: highlight.range
                    )
                else {
                    continue
                }
                attributed[range].foregroundColor = theme.color(
                    for: highlight.kind
                )
            }
            return attributed
        }

        fileprivate func attributedRange(
            in attributed: AttributedString,
            source: String,
            utf16Range: SourceRange
        ) -> Range<AttributedString.Index>? {
            let utf16 = source.utf16
            guard
                utf16Range.location >= 0,
                utf16Range.length >= 0,
                utf16Range.upperBound <= utf16.count
            else {
                return nil
            }

            let start16 = utf16.index(
                utf16.startIndex,
                offsetBy: utf16Range.location
            )
            let end16 = utf16.index(start16, offsetBy: utf16Range.length)

            guard
                let start = String.Index(start16, within: source),
                let end = String.Index(end16, within: source),
                let attributedStart = AttributedString.Index(
                    start,
                    within: attributed
                ),
                let attributedEnd = AttributedString.Index(
                    end,
                    within: attributed
                )
            else {
                return nil
            }

            return attributedStart..<attributedEnd
        }
    }

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    #Preview {
        FountainHighlightDemoView()
    }
#endif
