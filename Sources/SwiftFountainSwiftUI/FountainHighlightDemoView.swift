#if canImport(SwiftUI) && compiler(>=6.2)
    import SwiftFountain
    import SwiftUI

    private let defaultFountainDemoSource = """
        Title:
            _**BRICK & STEEL**_
            _**FULL RETIRED**_
        Credit: Written by
        Author: Stu Maschwitz
        Source: Story by KTM
        Draft date: 1/27/2012
        Contact:
            Next Level Productions
            1588 Mission Dr.
            Solvang, CA 93463

        EXT. BRICK'S PATIO - DAY

        A gorgeous day.  The sun is shining.  But BRICK BRADDOCK, retired police detective, is sitting quietly, contemplating -- something.

        The SCREEN DOOR slides open and DICK STEEL, his former partner and fellow retiree, emerges with two cold beers.

        STEEL
        Beer's ready!

        BRICK
        Are they cold?

        STEEL
        Does a bear crap in the woods?

        Steel sits.  They laugh at the dumb joke.

        STEEL
        (beer raised)
        To retirement.

        BRICK
        To retirement.

        They drink long and well from the beers.

        And then there's a long beat.
        Longer than is funny.
        Long enough to be depressing.

        The men look at each other.

        STEEL
        Screw retirement.

        BRICK ^
        Screw retirement.

        SMASH CUT TO:

        INT. TRAILER HOME - DAY

        This is the home of THE BOY BAND, AKA DAN and JACK.  They too are drinking beer, and counting the take from their last smash-and-grab.  Money, drugs, and ridiculous props are strewn about the table.

                    JACK
                (in Vietnamese, subtitled)
            *Did you know Brick and Steel are retired?*

                    DAN
            Then let's retire them.
            _Permanently_.

        Jack begins to argue vociferously in Vietnamese (?), But mercifully we...

                        CUT TO:

        EXT. BRICK'S POOL - DAY

        Steel, in the middle of a heated phone call:

        STEEL
        They're coming out of the woodwork!
        (pause)
        No, everybody we've put away!
        (pause)
        Point Blank Sniper?

        .SNIPER SCOPE POV

        From what seems like only INCHES AWAY.  _Steel's face FILLS the *Leupold Mark 4* scope_.

        STEEL
        The man's a myth!

        Steel turns and looks straight into the cross-hairs.

        STEEL
        (oh crap)
        Hello...

        CUT TO:

        .OPENING TITLES

        > BRICK BRADDOCK <
        > & DICK STEEL IN <

        > BRICK & STEEL <
        > FULL RETIRED <

        SMASH CUT TO:

        EXT. WOODEN SHACK - DAY

        COGNITO, the criminal mastermind, is SLAMMED against the wall.

        COGNITO
        Woah woah woah, Brick and Steel!

        Sure enough, it's Brick and Steel, roughing up their favorite usual suspect.

        COGNITO
        What is it you want with me, DICK?

        Steel SMACKS him.

        STEEL
        Who's coming after us?

        COGNITO
        Everyone's coming after you mate!  Scorpio, The Boy Band, Sparrow, Point Blank Sniper...

        As he rattles off the long list, Brick and Steel share a look.  This is going to be BAD.

        CUT TO:

        INT. GARAGE - DAY

        BRICK and STEEL get into Mom's PORSCHE, Steel at the wheel.  They pause for a beat, the gravity of the situation catching up with them.

        BRICK
        This is everybody we've ever put away.

        STEEL
        (starting the engine)
        So much for retirement!

        They speed off.  To destiny!

        CUT TO:

        EXT. PALATIAL MANSION - DAY

        An EXTREMELY HANDSOME MAN drinks a beer.  Shirtless, unfortunately.

        His minion approaches offscreen:

        MINION
        We found Brick and Steel!

        HANDSOME MAN
        I want them dead.  DEAD!

        Beer flies.

        > BURN TO PINK.

        > THE END <
        """

    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    /// A color palette used by `FountainHighlightDemoView`.
    ///
    /// The theme maps `FountainHighlightKind` values to SwiftUI colors. It is
    /// intended for the bundled demo view and can also serve as a small example
    /// of how editor code may translate parser output into presentation.
    public struct FountainHighlightTheme {
        /// The color for title-page keys.
        public var titlePageKey: Color

        /// The color for title-page values.
        public var titlePageValue: Color

        /// The color for scene headings.
        public var sceneHeading: Color

        /// The color for action text.
        public var action: Color

        /// The color for character cues.
        public var characterCue: Color

        /// The color for dialogue.
        public var dialogue: Color

        /// The color for parentheticals.
        public var parenthetical: Color

        /// The color for transitions.
        public var transition: Color

        /// The color for centered text.
        public var centered: Color

        /// The color for lyrics.
        public var lyric: Color

        /// The color for sections.
        public var section: Color

        /// The color for synopses.
        public var synopsis: Color

        /// The color for page breaks.
        public var pageBreak: Color

        /// The color for notes.
        public var note: Color

        /// The color for boneyard ranges.
        public var boneyard: Color

        /// Creates a highlight theme with explicit colors for every highlight kind.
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

        /// The default demo palette.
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

        /// Returns the configured color for a highlight kind.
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
    /// A small SwiftUI text-editing demo for SwiftFountain highlighting.
    ///
    /// This view is intentionally separate from the core `SwiftFountain` target.
    /// Production editors will usually build their own text system integration
    /// using `FountainParser`, `FountainHighlight`, and `FountainInlineStyle`.
    public struct FountainHighlightDemoView: View {
        @State private var attributedSource: AttributedString
        @State private var isApplyingHighlights = false
        private let parser = FountainParser()
        private let theme: FountainHighlightTheme

        /// Creates the demo view with bundled sample Fountain text.
        public init(theme: FountainHighlightTheme = .standard) {
            self.theme = theme
            _attributedSource = State(
                initialValue: AttributedString(defaultFountainDemoSource)
            )
        }

        /// Creates the demo view with caller-provided Fountain source.
        public init(source: String, theme: FountainHighlightTheme = .standard) {
            self.theme = theme
            _attributedSource = State(initialValue: AttributedString(source))
        }

        /// The editable highlighted text view.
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

            for style in document.inlineStyles {
                guard
                    let range = attributedRange(
                        in: attributed,
                        source: document.source,
                        utf16Range: style.range
                    )
                else {
                    continue
                }

                switch style.kind {
                case .italic:
                    attributed[range].inlinePresentationIntent = .emphasized
                case .bold:
                    attributed[range].inlinePresentationIntent =
                        .stronglyEmphasized
                case .boldItalic:
                    attributed[range].inlinePresentationIntent = [
                        .emphasized,
                        .stronglyEmphasized,
                    ]
                case .underline:
                    attributed[range].underlineStyle = .single
                }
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
