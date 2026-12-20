# Theme -- the ONE place the system's LOOK is decided: its named colours, the colour each piece of
# chrome paints with, its font roles, its chrome metrics and its shadows. PreferencesAndSettings
# keeps BEHAVIOUR (input, timing, thresholds); anything that changes only what the world looks
# like lives here.
#
# A world builds its theme as it is constructed and reaches it as the static WorldWdgt.theme, a
# sibling of WorldWdgt.preferencesAndSettings. A snapshot never saves or restores it: a look is not
# user state, so a restored world wears the look of the page that loads it.
#
# Every value is assigned in the constructor, because a class-level default may not reference
# another class (the boot dependency scanner sees only declaration-level edges) and most values
# here are Colors. A reader copies a value where it needs it (a constructor taking its fill, a
# layout reading a metric); nothing holds the theme object itself, which is why it carries no
# serialization or duplication marker.

class Theme

  constructor: ->

    # ---- PALETTE ---------------------------------------------------------------------------
    # The design system's named colours, at their DRAFT values (the token table in
    # docs/architecture/visual-design-system.md). A palette colour paints nothing by itself:
    # the ROLES below point at palette colours surface by surface, as each surface adopts the
    # design, and until a role does so it keeps the value its surface paints with today.
    @ink = Color.create 0x1E, 0x1E, 0x1C
    @chromeDark = Color.create 0x4A, 0x4A, 0x46
    @chrome = Color.create 0xE2, 0xE2, 0xDE
    @line = Color.create 0xC9, 0xC9, 0xC4
    @frame = Color.create 0xB9, 0xB9, 0xB4
    @chip = Color.create 0xD2, 0xD2, 0xCD
    @desk = Color.create 0xEC, 0xEC, 0xE8
    @plate = Color.create 0xF4, 0xF4, 0xF1
    @item = Color.create 0xF0, 0xF0, 0xEC
    @panel = Color.create 0xFA, 0xFA, 0xF8
    @paper = Color.create 0xFF, 0xFF, 0xFF
    @muted = Color.create 0x6A, 0x6A, 0x66
    @muted2 = Color.create 0x8A, 0x8A, 0x85
    @muted3 = Color.create 0xA5, 0xA5, 0xA0
    @text2 = Color.create 0x55, 0x55, 0x4F
    @code = Color.create 0x3A, 0x3A, 0x36
    # the pale tints SOURCE CODE stands on (codeLooks): a comment's note, a string's, a constant's
    @codeNote = Color.create 0xF6, 0xF1, 0xDE
    @codeStringTint = Color.create 0xE2, 0xF0, 0xDC
    @codeConstantTint = Color.create 0xEE, 0xE2, 0xF4
    @grip = Color.create 0xBD, 0xBD, 0xB8
    @disabledText = Color.create 0xB9, 0xB9, 0xB4
    @accent = Color.create 0x2F, 0x5B, 0xEA
    # the accent at 12% (0x1F of 0xFF): the fill of an "on" or selected control
    @accentTint = Color.create 0x2F, 0x5B, 0xEA, 0x1F / 255
    # the accent at 20% (0x33 of 0xFF): a place a release would put what the hand carries
    @accentWash = Color.create 0x2F, 0x5B, 0xEA, 0x33 / 255
    @danger = Color.create 0xC4, 0x32, 0x1C
    @scrollbar = Color.create 30, 30, 28, 0.35

    # ---- ROLES -----------------------------------------------------------------------------
    # What each piece of chrome paints with. A role names ONE surface, so a surface can be
    # restyled without moving another: two surfaces that paint the same colour today still hold
    # two roles (a plain list's selected row and a member list's both wear the accent's tint, each
    # through its own role).

    # the pop-up (menu and prompt) header band: its fill, its title text, and the 1 px rule the
    # band paints as its own bottom edge (redesign plan §2, rule D: the band's own edge).
    @menuHeaderFill = @paper
    @menuHeaderText = @muted2
    @menuHeaderRule = @chrome
    # a pop-up's body -- a TRANSIENT frame, a menu or a prompt (pinned, it wears a window's body):
    # its 1 px border stroke and its fill (FrameWdgt._frameLook).
    @menuStroke = @frame
    @menuBodyFill = @paper
    # a POP-UP's rows panel (the CommandPanelWdgt a menu or a prompt stacks its rows in): no fill and
    # no stroke -- the pop-up's body is the box around its rows, and the pop-up turns the panel off
    # besides (alpha 0), so a second box never doubles the body's border.
    @menuRowsPanelFill = Color.TRANSPARENT
    # a plain LIST's rows panel (the CommandPanelWdgt a ListWdgt without a memberFactsQuery stacks its
    # rows in): no fill and no stroke at all, so the list's own plane shows around and between its
    # rows (the draft's list, as a member list's).
    @listRowsPanelFill = Color.TRANSPARENT
    # a MEMBER list's rows panel: no fill and no stroke at all, so whatever the list stands on shows
    # around and between its rows.
    @memberRowsPanelFill = Color.TRANSPARENT
    # a MENU row (a MenuItemWdgt in a menu, and one lifted out of a pinned menu or duplicated
    # onto the desktop): its fill at rest -- the pop-up
    # body's own paper, so a row in a pop-up shows no box of its own and a standalone row keeps a
    # paper box -- and the ink of its label ...
    @menuRowFill = @paper
    @menuRowText = @ink
    # ... the PLATE it wears over its whole box while hovered, and while pressed (rounded at
    # menuRowPlateRadius; outside the plate's corners its rest fill shows) ...
    @menuRowHoverFill = @desk
    @menuRowPressFill = @chrome
    # ... the grip bar it paints along its left edge while a PINNED menu hands it out ...
    @menuRowGrip = @grip
    # ... and the ink of its two INDICATORS (MenuRowIndicatorWdgt), the same at rest, hovered and
    # pressed: the chevron at its right edge saying the row opens a submenu, and the tick in its
    # leading column saying the row's choice is the current one.
    @menuRowSubmenuChevron = @muted3
    @menuRowTick = @ink
    # ... and, while the row is DISABLED (its action refused: MenuItemWdgt.isDisabled), the ONE ink of
    # everything it draws -- its label, its tick, its chevron and its picture: the ink of a disabled
    # button's label and of a dimmed tool's glyph. A disabled row keeps its shape and loses contrast.
    @menuRowDisabledText = @disabledText
    # the rule a pop-up's group divider paints across its band (DividerWdgt; redesign plan §2,
    # rule D: a band painting its own rule).
    @menuDivider = @chrome
    # a plain LIST row (a MenuItemWdgt in a plain list's rows panel; the draft's §7.1 list row, as a
    # member row): its fill at rest, none, so the list's plane shows; the PLATE it wears while the
    # pointer is over it at rest, the menu row's hover; the PLATE it wears while it is its list's
    # selection, and while pressed, the accent's translucent tint (each plate listRowPlateHeight tall
    # from its top, rounded at listRowPlateRadius); and the ink of its label (a list's format may give
    # an entry an ink of its own). No hairline between two rows: the plates tell them apart.
    @listRowFill = Color.TRANSPARENT
    @listRowHoverFill = @desk
    @listRowSelectedFill = @accentTint
    @listRowText = @ink
    # a MEMBER row (MemberRowWdgt: a row of an inspector's member list, MemberListWdgt -- a kind tag, then
    # the member's name): its fill at rest, none, so whatever its list stands on shows; and the PLATE
    # it wears while it is its list's selection, and while pressed, the accent's translucent tint ...
    @memberRowFill = Color.TRANSPARENT
    @memberRowSelectedFill = @accentTint
    # ... the ink of its member's name, and of a DIMMED one's (a member its subject's own class does
    # not declare) ...
    @memberRowNameText = @ink
    @memberRowDimmedNameText = @muted
    # ... and the ink of its kind tag ("fn", "var"), at rest and while the row is selected.
    @memberRowTagText = @muted2
    @memberRowSelectedTagText = @accent

    # a tooltip's PLATE: its fill (a plate carries no border, so it has no stroke) and the ink of
    # its text.
    @tooltipFill = @plate
    @tooltipText = @ink
    # the SPEECH BUBBLE (SpeechBubbleWdgt, the placeable callout, its tail included): a plate's fill
    # inside a 1 px border, read as it paints while it holds no colour of its own (its _surfaceFill
    # / _surfaceStroke, which BoxyAppearance asks) ...
    @speechBubbleFill = @plate
    @speechBubbleStroke = @line
    # ... and the ink of its text, given to the text as the bubble builds it (in fonts.speechBubble,
    # italic, scaled to fit the bubble).
    @speechBubbleText = @ink

    # the fill of a window's title strip on the desktop (an external frame) and of a card's (nested
    # in a real container, a docked band included). A strip carries no stroke: the line it draws is
    # its rule, barRule.
    @windowBarFill = @chrome
    @cardBarFill = @chrome
    # the 1 px rule a window's or a card's strip draws along the edge that faces its frame's content
    # (redesign plan §2, rule D: the band's own edge -- unlike seamRule, the gap between two panes).
    @barRule = @line
    # the title text in a window's or a card's strip.
    @windowTitleText = @muted
    # the ink of the glyphs a strip's pieces draw (close, collapse / uncollapse, the edit toggle's)
    # at rest: in a window's strip, and in a card's (a docked band's included) ...
    @windowBarGlyph = @muted
    @cardBarGlyph = @text2
    # the GRIP MARK a card's strip shows where it shows no piece and no title -- the handle of a
    # docked band no thicker than its strip (FrameStripAppearance): quieter than the strip's glyphs.
    # The mark is a band's, and a band is a card: a window's look names no mark ink, so a window strip
    # showing nothing (narrowed below its one piece) paints no mark.
    @cardBarGripMark = @muted
    # ... and the ink a strip glyph takes while it is hovered or pressed, in either strip (the
    # glyph recolours in place: no plate is drawn behind it).
    @barGlyphActive = @ink
    # the edit-mode toggle a strip carries (EditIconButtonWdgt): its track, the knob sliding along it
    # and the icon standing on the knob. The icon off the knob rests in the strip's glyph ink and
    # takes barGlyphActive while the toggle is hovered or pressed, like every strip glyph.
    @barToggleTrack = @line
    @barToggleKnob = @paper
    @barToggleKnobGlyph = @ink
    # the ink of an ICON BUTTON's glyph that no strip inks (an IconButtonWdgt standing on its own: the
    # demo's close icon, a pointer's close button), read as it is painted
    # (IconButtonWdgt._fillForMyState): at rest, and while it is hovered or pressed. A strip inks the
    # glyphs it carries itself, with the bar glyph roles above (IconButtonWdgt.setGlyphInk).
    @iconButtonGlyph = @muted
    @iconButtonGlyphActive = @ink
    # a window's body (a persistent frame on the desktop, a pinned pop-up included): its 1 px
    # frame stroke and its fill (FrameWdgt._frameLook).
    @windowFrameStroke = @frame
    @windowBodyFill = @paper
    # the FOCUSED window -- the frontmost top-level window, the one the user works in, a pinned
    # pop-up and a window riding the hand included (WorldWdgt._deriveFocusedFrame) -- wears these
    # where every other window wears the roles above (FrameWdgt._frameLook): its strip's fill, the
    # rule its strip draws along the edge facing its content (undefined: no rule), the ink of its
    # strip's glyphs at rest and while one is hovered or pressed, its title's ink, and its body's
    # 1 px frame stroke. Its title's weight is fonts.focusedWindowTitle's, and its shadow
    # focusedWindowShadowAlpha. A card and a docked band are never focused. The look is the draft's
    # (docs/archive/redesign/UI-guidelines.md §6.2): a dark strip with no rule, light glyphs and a
    # paper title on it, a dark border. The glyphs rest in chrome and light to paper while hovered or
    # pressed, so a press still reads on the dark strip (focus-and-selection plan D5).
    @focusedWindowBarFill = @chromeDark
    @focusedWindowBarRule = undefined
    @focusedWindowBarGlyph = @chrome
    @focusedWindowBarGlyphActive = @paper
    # the edit-mode toggle on the dark strip: a recessed track, a knob in the desk's colour, and the
    # icon off the knob a step dimmer than the strip's other glyphs, so the one on the knob reads as
    # the current mode.
    @focusedWindowBarToggleTrack = @code
    @focusedWindowBarToggleKnob = @desk
    @focusedWindowBarToggleGlyph = @frame
    @focusedWindowTitleText = @paper
    @focusedWindowFrameStroke = @chromeDark
    # a card's body (a persistent frame nested in a real container, a docked band included): its
    # 1 px border stroke and its fill (FrameWdgt._frameLook).
    @cardFrameStroke = @line
    @cardBodyFill = @paper

    # the GENERIC PANEL look -- a bare PanelWdgt, a bare ViewportWdgt (and the plane it scrolls, which
    # wears its viewport's look), and any panel or viewport whose class or builder gives it no look of
    # its own -- read as the surface paints while it holds no colour of its own (PanelWdgt /
    # ViewportWdgt._surfaceFill, _surfaceStroke): its fill and its 1 px border ...
    @panelFill = @panel
    @panelStroke = @line
    # ... and the border of such a panel or viewport when it is a WINDOW'S WHOLE CONTENT (its frame's
    # contents, asked from where it stands as it paints: FrameWdgt.isMyContents), and of the bin's
    # pane (its window's content down to its footer band, BinWdgt): the frame's border and its
    # strip's rule run along it.
    @windowContentPanelStroke = undefined
    # the PAPER a canvas's raster is laid on (CanvasWdgt: Draw's canvas, a factory canvas; its
    # _surfaceFill), read as the raster is made, enlarged or cleared while the canvas holds no colour
    # of its own.
    @canvasFill = @paper
    # the rule between two panes a container places 1 px apart (Widget._seamRects); draft §6.4.
    @seamRule = @chrome
    # a plain LIST's pane (ListWdgt: its viewport and the plane its rows panel stands on, read as they
    # paint; ListWdgt._defaultPaneFill).
    @listFill = @paper
    # the open bin's pane (BinWdgt dresses its viewport in it, and the plane inside wears it too); its
    # border is windowContentPanelStroke.
    @binViewportFill = @paper

    # the body of a text area (TextAreaWdgt: its viewport and the plane its text stands on, read as
    # they paint; TextAreaWdgt._defaultPaneFill), a mono text panel's and a patch node's text boxes'
    # included ...
    @textAreaFill = @paper
    # ... and the background of the TEXT it holds (a bare text area's, a mono text panel's, an editable
    # code pane's: TextAreaWdgt's constructor, configureAsMonoTextPanel, CodeAreaWdgt): none, so the
    # area's own pane shows behind its text.
    @textAreaTextFill = Color.TRANSPARENT
    # a CODE AREA's pane (CodeAreaWdgt._newCodeArea dresses it: the editor body of a script, a code
    # prompt, a console and an error log): its fill, and its border, none -- it is its window's
    # content down to its footer band, so the window's border, its strip's rule and its footer's rule
    # are its lines.
    @codePaneFill = @paper
    @codePaneStroke = undefined
    # the ink of SOURCE CODE: in a code pane -- a member editor's, a script's, a code prompt's, a
    # console's and an error log's -- which also takes fonts.code and codePanePadding, and in a patch
    # node's text boxes, which take fonts.code at their own padding.
    @codeText = @code
    # THE LOOKS OF SOURCE CODE, by the kind of each character (CodeScanner's kinds), in a code area that
    # shows CoffeeScript (TextWdgt.codeLooks): a tint filled behind the kind's characters, or the bold
    # face. A kind with none, plain, is drawn as any text is, and every glyph keeps the code's ink,
    # codeText: a pale tint and a weight both read on SWCanvas's one-pixel strokes, where an ink of the
    # kind's own colours only a few pixels of a glyph. A comment's tint is a NOTE: the comment lines of
    # a paragraph stand on one block of it, codeNoteMargin out from their text on either side.
    @codeLooks = []
    @codeLooks[CodeScanner.COMMENT] = tint: @codeNote
    @codeLooks[CodeScanner.STRING] = tint: @codeStringTint
    @codeLooks[CodeScanner.CONSTANT] = tint: @codeConstantTint
    @codeLooks[CodeScanner.KEYWORD] = bold: true
    @codeLooks[CodeScanner.DEFINITION] = bold: true
    @codeNoteMargin = 4
    # the MODIFIED MARK of a code pane (ModifiedTextTriangleAnnotationWdgt: the triangle in the
    # top-left corner of a script's, a code prompt's or a member editor's code pane, shown while
    # its text differs from the text it started with), read as the mark paints while it holds no
    # colour of its own (its _surfaceFill, which UpperRightTriangleAppearance asks).
    @codePaneModifiedMark = @muted3
    # the fill of a one-line text-entry FIELD (StringFieldWdgt: a prompt's entry field), a borderless
    # well rounded at textFieldCornerRadius, read as the field is painted (StringFieldWdgt._surfaceFill,
    # StringFieldAppearance): the draft's item fill.
    @textFieldFill = @item
    # the text caret's fill (CaretWdgt; BlinkerWdgt takes it as its colour): the accent, the one look every
    # caret wears -- in a document, a prompt field, a code pane, a cell editor, a caption rename.
    # The caret is the editing FOCUS, which is what the accent marks. Its width and the gap it
    # stands after its slot are the caretWidth / caretGap metrics.
    @caretFill = @accent
    # the INK of a text that holds no colour of its own (every StringWdgt -- so every TextWdgt,
    # SimpleTextWdgt and paragraph too -- built without a `color` and never given one): a fixture's
    # text, a prompt's entry text, a sample's text. Read as the text paints its lines
    # (StringWdgt._drawTextLine), and part of the key of the text's buffer, so a changed role
    # re-renders it. A text whose builder gives it an ink (a title, a menu row, a document's
    # paragraph, code, a caption, the empty window's placeholder) paints in its own.
    @defaultTextInk = @ink
    # a text's SELECTION (every StringWdgt, so every TextWdgt and paragraph too), read as the text
    # paints (StringWdgt.drawSelection): the ink of the selected characters and the plate behind
    # each of them -- the draft's selected label plate, a solid accent with paper text. The plate
    # must be opaque: neighbouring characters' plates overlap by a pixel.
    @textSelectionText = @paper
    @textSelectionFill = @accent
    # the RULE of a text with a HEADER LINE (StringWdgt._drawHeaderUnderline: a document's divider,
    # a calculating patch node's "Formula" and "Output" labels, Fizzytiles' pane captions): 1 px
    # through the middle of its line, either side of its text, read as the text paints (it is part
    # of the key of the text's buffer, so a changed role re-renders it).
    @headerLineRule = @chrome

    # a SLIDER (SliderWdgt: a content slider, and a number prompt's): its TRACK, an opaque borderless
    # groove, while the slider holds no colour of its own and wears no scroll-indicator presentation
    # (SliderWdgt._surfaceFill) ...
    @sliderTrack = @chrome
    # ... and its THUMB (SliderButtonWdgt) in the button's look (visual-design-system §4.3), over the
    # stadium it is drawn as: its fill and 1 px border at rest, its fill hovered (its border stays
    # sliderThumbStroke), and its fill and darker border pressed (SliderButtonWdgt._fillForMyState /
    # _strokeForMyState). A fill override the thumb holds for a state (normalColor, highlightColor,
    # pressColor) is that state's fill instead.
    @sliderThumbFill = @paper
    @sliderThumbStroke = @line
    @sliderThumbHoverFill = @desk
    @sliderThumbPressFill = @chrome
    @sliderThumbPressStroke = @frame
    # the COLOUR PICKER (ColorPickerWdgt): its background, around and under its two palettes and its
    # swatch, read as it paints (ColorPickerWdgt._surfaceFill) ...
    @colorPickerFill = @paper
    # ... and a palette's CHOICE MARKER (PaletteAppearance, any PaletteWdgt), drawn over its colour
    # field in two tones so it reads over every hue the field shows: the OUTER tone for the ring's
    # outer circle and for the two hairlines framing the band of an off-map choice, the INNER tone for
    # the ring's inner circle. The palettes' gradients are content, not chrome.
    @paletteMarkerOuter = @ink
    @paletteMarkerInner = @paper
    # a viewport's SCROLL INDICATOR -- the two bars a viewport builds and presents
    # (SliderWdgt.showAsScrollIndicator). Its track: the fill a presented bar's track wears while
    # the bar holds no colour of its own (SliderWdgt._surfaceFill), and the alpha a FAT indicator
    # shows that track at (a thin one shows none) ...
    @scrollIndicatorTrack = @ink
    @scrollIndicatorTrackAlpha = 0.06
    # ... and its thumb: the scrollbar token at rest, thin or fat, and a darker ink while a fat one
    # is hovered and while it is pressed. Each carries its own alpha, which the thumb shows as it
    # is, never dimmed by a second one. An indicator's thumb draws no border.
    @scrollIndicatorThumb = @scrollbar
    @scrollIndicatorThumbHighlight = Color.create 0x1E, 0x1E, 0x1C, 0.5
    @scrollIndicatorThumbPress = Color.create 0x1E, 0x1E, 0x1C, 0.6

    # a BUTTON (SimpleButtonWdgt; visual-design-system §4.3): its fill and 1 px border at rest ...
    @buttonFill = @paper
    @buttonStroke = @line
    # ... its fill while hovered (its border stays buttonStroke) ...
    @buttonHoverFill = @desk
    # ... its fill and its darker border while pressed ...
    @buttonPressFill = @chrome
    @buttonPressStroke = @frame
    # ... the ink of a text face, enabled ...
    @buttonText = @ink
    # ... and, DISABLED, in every state: no fill at all (whatever lies behind the button shows),
    # its border, and the ink of a text face.
    @buttonDisabledFill = Color.TRANSPARENT
    @buttonDisabledStroke = @chrome
    @buttonDisabledText = @disabledText
    # a TOGGLE (LabelledToggleWdgt; visual-design-system §4.3, §4.8), OFF: no fill at all (whatever
    # lies behind the toggle shows), its 1 px border and the ink of its label ...
    @toggleOffFill = Color.TRANSPARENT
    @toggleOffStroke = @line
    @toggleOffText = @text2
    # ... OFF and hovered, its fill (its border stays toggleOffStroke), and OFF and pressed, its fill
    # and its darker border ...
    @toggleOffHoverFill = @desk
    @toggleOffPressFill = @chrome
    @toggleOffPressStroke = @frame
    # ... and ON, in every state: the accent's translucent tint, which composites over whatever the
    # toggle stands on, inside an accent border, and the accent as its label's ink.
    @toggleOnFill = @accentTint
    @toggleOnStroke = @accent
    @toggleOnText = @accent
    # a PLAIN button -- one with no look of its own, which wears ButtonWdgt's state fills: a bare
    # ButtonWdgt given an appearance, a SimpleRectangularButtonWdgt (the demo's simple button and the
    # demo switch's buttons) -- the button's look (visual-design-system §4.3): its fill at rest,
    # hovered and pressed, read as it is painted (ButtonWdgt._fillForMyState).
    @plainButtonFill = @paper
    @plainButtonHoverFill = @desk
    @plainButtonPressFill = @chrome
    # a RECTANGULAR button's border (SimpleRectangularButtonWdgt, read as it is painted: its
    # _surfaceStroke; the paint tools built on it paint none).
    @rectangularButtonStroke = @line

    # a plain resize / move / rotate HANDLE (HandleWdgt, painted by HandleAppearance: a halo's handles,
    # a demo handle), the button's look (visual-design-system §4.3) over
    # its whole box, rounded at handlePlateRadius: its PLATE's fill and 1 px border at rest, its fill
    # hovered (its border stays handlePlateStroke), its fill and darker border pressed, and the ink of
    # the glyph on it, the same in every state.
    @handlePlateFill = @paper
    @handlePlateStroke = @line
    @handlePlateHoverFill = @desk
    @handlePlatePressFill = @chrome
    @handlePlatePressStroke = @frame
    @handleGlyph = @ink
    # the ink of a frame's resize GRIP (FrameGripWdgt): its three strokes at rest, and while the pointer
    # is over it or a press on it stands.
    @frameGripInk = @grip
    @frameGripActiveInk = @ink
    # the GRIP that lifts an item of a document being edited (ItemGripWdgt, painted by
    # ItemGripAppearance): the fill of its BAR, the item's height, in the item's own tone at rest, so a
    # text's bar and its block read as one, a step darker while the pointer rests on it and a step
    # darker again while a press on it stands -- the strip's cell grey, then a chip's -- and the ink of
    # the house's grip dots on it, the same in every state: a band's strip's.
    @itemGripFill = @item
    @itemGripHoverFill = @chrome
    @itemGripPressFill = @chip
    @itemGripMark = @muted
    # the GRIP STRIP a window's grip lies in, along its bottom edge (FrameBodyAppearance): its fill,
    # and the rule along its top edge, the edge that faces the frame's content. It wears the light
    # strip's two whatever the window's focus: focus dresses the title strip, which is what names the
    # window, and this strip names nothing. Its rule is barRuleWidth thick.
    @frameGripStripFill = @windowBarFill
    @frameGripStripRule = @barRule

    # a world's own fill, under everything: the desk a world shows when createDesktop has not
    # furnished it (the test world).
    @worldFill = @desk
    # the index page's desktop colour, under its wallpaper (createDesktop sets it): the desk too.
    @desktopFill = @desk
    # a DESKTOP ICON (WidgetHolderWithCaptionWdgt; DesktopIconAppearance paints its tile and plate):
    # its TILE's fill and 1 px border at rest ...
    @desktopIconTileFill = @paper
    @desktopIconTileStroke = @line
    # ... its fill hovered (its border stays desktopIconTileStroke), and its fill and darker border
    # pressed -- the button's rule (visual-design-system §4.3), on a desktop link (DesktopLinkWdgt) ...
    @desktopIconTileHoverFill = @desk
    @desktopIconTilePressedFill = @chrome
    @desktopIconTilePressedStroke = @frame
    # ... the ink its glyph is built with, the same in every state ...
    @desktopIconGlyph = @ink
    # ... the fill of its label PLATE (a plate carries no border) ...
    @desktopIconPlateFill = @plate
    # ... and the ink of its caption, on the plate (WidgetHolderWithCaptionWdgt.inkForChildText, read
    # as the caption paints).
    @desktopCaptionText = @ink
    # the SELECTED desktop icon -- the icon the editor focus selects (WorldWdgt.isSelectedIcon; never
    # while a caret is in its caption) -- wears these, read as it paints, where every other icon wears
    # the roles above: its tile's BORDER, a ring desktopIconTileSelectedStrokeWidth wide inside the tile
    # in place of its state's 1 px border (DesktopIconAppearance; its tile's FILL stays its state's),
    # its plate's fill, and its caption's ink.
    # The draft's selected icon (UI-guidelines §5.2, §5.3): an accent ring round the tile, and the
    # label read like selected text, paper on a solid accent plate (visual-design-system §4.8).
    @desktopIconTileSelectedStroke = @accent
    @desktopIconPlateSelectedFill = @accent
    @desktopIconCaptionSelectedText = @paper

    # the dwell-to-arm charging ring: a filled segment, in the accent like the candidate's outline,
    # over the empty segments' opaque track.
    @dragArmRingFilled = @accent
    @dragArmRingEmpty = @line
    # the outline around a receptive drop candidate: the receiver the release reaches ...
    @dropCandidateOutline = @accent
    # ... and around a view-mode target that declines the drop.
    @dropReluctantOutline = @line
    # the WASH laid over a PLACE a release would put what the hand carries, where nothing stands yet (the
    # band a dock would make; Highlight.landingAreaStyle): a ring there would read as a strip of
    # what lies under it, selected. Strong enough to read as a band over a page's white and over a
    # paragraph's plate, where the hover wash's tint would be lost, with the text under it still reading.
    @dropLandingWash = @accentWash
    # the outline around the window a frame's grip would resize, while the pointer is over the grip
    # or a press on it stands (FrameGripWdgt).
    @resizeTargetOutline = @accent
    # the outline a paint tool shows over a drawing where it would land, in front of the drawing
    # (MarkWdgt.previewDot, shown by ToolFeedbackWdgt): feedback over the person's own pixels, in the
    # accent like the outlines above.
    @paintPreviewOutline = @accent
    # the status label that follows the pointer through an armed drag, and the "view-only" badge (a
    # secondary label).
    @dragLabelText = @ink
    @dragBadgeText = @muted2
    # the WASH laid over a highlighted widget (a menu row that stands for a widget -- a hierarchy
    # menu's, a chooser's -- lights that widget up this way while hovered; Highlight.paintWash):
    # the accent's tint, translucent by its own alpha and painted at full widget alpha, so the
    # widget under it shows through one layer of tint and no more.
    @hoverHighlightWash = @accentTint
    # the SELECTION OUTLINE: the ring the editor-focus selection draws inside the box of the widget
    # an op will act on (Widget._drawSelectionOverlay, from WorldWdgt._widgetBeingEdited; never one a
    # caret is in -- the caret, in the accent too, says "focus" there), or around a window's page in
    # the window's gutter (FrameWdgt._paintPageSelectionRing), or around a viewport's plane in the
    # viewport's margin (ViewportWdgt._drawSelectionOverlay): the accent, which says "selected"
    # (visual-design-system §4.8), the drop outline's painter at its own width, selectionOutlineWidth.
    @selectionOutline = @accent

    # the "Edit layout" scaffold's LAYOUT CHROME (painted by LayoutChromeAppearance: a division's
    # adders and a content stack's drop slots, LayoutElementAdderOrDropletWdgt; a spacer,
    # LayoutSpacerWdgt) in the handles' look over its whole box, rounded at layoutChromePlateRadius:
    # its PLATE's fill and 1 px border at rest, its fill hovered (its border stays
    # layoutChromePlateStroke), its fill and darker border pressed (an adder under a press; a spacer
    # has no pressed look), and the ink of the glyph on it, the same in every state: an adder's plus
    # and a spacer's double arrow.
    @layoutChromePlateFill = @paper
    @layoutChromePlateStroke = @line
    @layoutChromePlateHoverFill = @desk
    @layoutChromePlatePressFill = @chrome
    @layoutChromePlatePressStroke = @frame
    @layoutChromeGlyph = @ink
    # a SPLIT'S PIECE (painted by SplitPieceAppearance: a division stack's divider,
    # StackElementsSizeAdjustingWdgt, and the inspector's split button that joins it as a tab,
    # SplitGripWdgt): ONE flat plate with no outline, its tone at rest, while the pointer rests on
    # either part of the piece, and while either part is pressed or dragged -- a tone step of the WHOLE
    # piece, both parts lit together -- and the ink of its grip dots, the same in every state: the
    # divider's along its length and the split button's field, quieter.
    @splitPieceFill = @chrome
    @splitPieceHoverFill = @chip
    @splitPiecePressFill = @line
    @layoutAdjusterGripMark = @muted
    # an EMPTY ICON HOLDER's drop placeholder (SimpleDropletWdgt, painted by SimpleDropletAppearance):
    # the fill of its borderless well and the ink of the plus on it, the same in every pointer state
    # (a placeholder, not a button).
    @dropletWellFill = @desk
    @dropletGlyph = @muted3

    # a TOOL CELL (GlassBoxBottomWdgt: the 44 x 44 cell a toolbar's tool stands in, whose look is its
    # tool's state; a toolbar's overflow chevron, standing in no cell, wears the same look): its fill
    # at rest -- none, so whatever the strip stands on shows around the tool's glyph -- while its tool
    # is hovered, while its tool is pressed, and while its tool is the ACTIVE one (the armed paint
    # tool), hovered or not; pressed wins over active. A cell whose tool has nothing to act on is
    # DIMMED and keeps its rest fill in every pointer state. A cell has no border in any state.
    @toolCellFill = Color.TRANSPARENT
    @toolCellHoverFill = @desk
    @toolCellPressedFill = @chrome
    @toolCellActiveFill = @desk
    # how far inside a tool cell's box its state PLATE is painted (ToolCellAppearance), on every side:
    # the cell stays the 44 target (G3), and the plate keeps clear of the border lines of a band as
    # deep as its cells. The overflow chevron's plate takes it too.
    @toolCellPlateInset = 3
    # the ink of a TOOLBAR's glyphs -- a text tool's face, a creator button's, a paint tool's, the
    # overflow chevron -- the same in every pointer state (the cell under a glyph shows the state) ...
    @toolbarGlyph = @ink
    # ... and of a toolbar glyph whose tool has nothing to act on (a property tool in a DIMMED cell:
    # EditorContentPropertyChangerButtonWdgt._fillForMyState): the disabled ink of buttons
    # (buttonDisabledText).
    @toolbarGlyphDimmed = @disabledText

    # the BODY of an inspector browser (InspectorBrowserWdgt paints it, in a window or with none): under
    # every inspector's bands and panes, the draft's panel ...
    @inspectorBodyFill = @panel
    # ... and an inspector's panes' fill (a member list's list and a member editor's code area,
    # viewports and planes alike, and the background of the code area's text) and their border
    # (MemberListWdgt and MemberEditorWdgt dress each pane in them as they build it, and a pane taken
    # out keeps them): none, so the browser's body and the bands' rules show through them.
    @inspectorPaneFill = Color.TRANSPARENT
    @inspectorPaneStroke = undefined
    # the ink of an inspector's TITLE, its subject's name in its header (InspectorWdgt; its class button
    # wears the button roles, above).
    @inspectorHeaderTitle = @ink
    # the ink of the CHEVRON between two levels of an inspector browser's TRAIL (InspectorBrowserWdgt: a
    # MenuRowIndicatorWdgt drawing the mark a menu row's submenu chevron draws), the same in every state:
    # the menu row's muted ink, in a role of its own, since it is another surface (menuRowSubmenuChevron
    # is the row's).
    @inspectorTrailChevron = @muted3

    # the analog CLOCK (AnalogClockAppearance paints its face and marks, AnalogClockWdgt's hand
    # methods its hands and centre dot): its FACE, an opaque disc with no border ...
    @clockFace = @paper
    # ... the four MARK dots at 12, 3, 6 and 9: the draft's own grey, held here at the draft's value
    # because no palette token carries it ...
    @clockMark = Color.create 0x9A, 0x9A, 0x95
    # ... its hour and minute hands ...
    @clockHourHand = @ink
    @clockMinuteHand = @ink
    # ... and its second hand and the centre dot over the hands, in the accent: the clock's live
    # hand is the accent's one use that is not a state (visual-design-system §2).
    @clockSecondHand = @accent
    @clockCentreDot = @accent

    # the SPREADSHEET's grid (SimpleSpreadsheetWdgt; its header cells and data cells paint it): a
    # HEADER cell's fill -- the column letters across the top, the row numbers down the left and the
    # corner between them -- and the ink of its letter or number ...
    @spreadsheetHeaderFill = @desk
    @spreadsheetHeaderText = @muted2
    # ... the RULE under the letter row and right of the number column, and the GRIDLINE between any
    # other two cells: 1 px edges, each stroked by the cell or header along its own top or left
    # (SimpleSpreadsheetWdgt.paintGridEdges). The sheet's outer top and left boundary carries no
    # edge: the window's strip rule and frame border are the lines there ...
    @spreadsheetHeaderRule = @line
    @spreadsheetGridline = @chrome
    # ... a gridline of a sheet in VIEW mode, fainter: there the grid is nothing to aim at, and it
    # recedes behind what the cells say ...
    @spreadsheetGridlineViewing = @item
    # ... the 2 px ring the SELECTED cell draws inside its own edges ...
    @spreadsheetSelectionRing = @accent
    # ... and the ink of a cell's text: a value's -- at rest, and typed into the cell's editor --
    # and an error value's ("#SYNTAX", "#ERR", "#LOOP").
    @spreadsheetValueText = @ink
    @spreadsheetErrorText = @danger

    # a PATCH NODE (CalculatingPatchNodeWdgt, and the experimental DiffingPatchNodeWdgt and
    # RegexSubstitutionPatchNodeWdgt): the ink of its FIELD LABELS (a calculating node's "Formula"
    # and "Output", in fonts.buttonLabel over their header line), the draft's secondary labels ...
    @patchNodeFieldLabelText = @muted2
    # ... and the 1 px border of its TEXT BOXES (PatchNodeWdgt._newTextBox: the mono text panels its
    # formula, regex, substitution and output stand in, their text in fonts.code and codeText).
    @patchNodeTextBoxStroke = @line
    # the PINOUT overlay's labels (PinoutsOverlay, a dev affordance: each names the widget it points
    # at): their ink. Not the accent: a pinout marks no state.
    @pinoutLabelText = @ink

    # the background of an editable text item: a document's title and paragraphs, the stack and
    # document samples, the templates, the welcome and how-to-save texts, and the placeholder an
    # empty window shows. In view mode a document's item melts into its page instead
    # (SimpleTextWdgt.blendInWithPanelColor).
    @editableItemFill = @item
    # the ink of the PLACEHOLDER an empty window shows ("Drop a widget in here",
    # FrameContentsPlaceholderText): a hint standing in for the missing contents, not content, so
    # its builder gives it this ink as it builds it, over a text's default ink.
    @framePlaceholderText = @muted2
    # a DOCUMENT's page (DocumentViewportWdgt): its fill in view mode, with no border -- a borderless
    # sheet whose edge is where this fill ends, inside the room its window keeps round it (in edit mode
    # it wears contentEditingFill there) or bare on the desk ...
    @documentPageFill = @paper
    # ... and the ink of a document's text (DocumentViewportWdgt.getNormalParagraph), which also
    # takes fonts.document.
    @documentText = @ink
    # the stack sample's page (a bare VerticalStackViewportWdgt, and the stack it scrolls, which wears
    # it: VerticalStackViewportWdgt._defaultPaneFill): its fill. Its border is every viewport's,
    # panelStroke (windowContentPanelStroke as a window's whole content).
    @stackViewportFill = @panel
    # a bare VERTICAL STACK (a VerticalStackPanelWdgt that is not the plane of a viewport, whose look
    # it wears), read as it paints while it holds no colour of its own (its _surfaceFill and
    # _surfaceStroke): its fill and its 1 px border (undefined: none). As a window's whole content it
    # draws no border: the frame's border and its strip's rule run along it.
    @stackPanelFill = @panel
    @stackPanelStroke = @line
    # the PAGE of the Slides Maker, the Dashboards Maker, the Generic panel and Patch programming
    # (StretchablePanelWdgt, both read as it paints): its fill in view mode (contentEditingFill while its
    # window is edited), and the 1 px EDGE that marks the sheet's extent (StretchablePanelAppearance) --
    # along a side where its container letterboxes it, its own boundary against the room around it, and
    # none along a side flush with its container, where what lies past the container's edge (a window's
    # frame, its strip's rule or a docked band, the desk) is the boundary. In a window's room, where the
    # window's body and the room are paper (and the page too, in view mode), on all four sides while the
    # window is edited or while the page is letterboxed on any side, and none while it fills its room in
    # view mode. A sheet draws the same edge off a window (SheetAppearance), none in its window's room.
    @stretchablePageFill = @paper
    @stretchablePageEdge = @line
    # a Maker's CONTENT WHILE ITS WINDOW IS EDITED -- a document, a drawing area, a sheet, a page, each
    # standing in the room its window keeps round it (FrameWdgt.showsContentExtentOf): its fill, in
    # place of its own view fill, so the room round it, in the window body's fill, shows where the
    # content ends and why it stands in from the toolbars and the window's lines. In view mode the
    # content shows its own fill again (documentPageFill, windowBodyFill, stretchablePageFill; a sheet
    # nothing of its own) and stands alone. A colour a person or a builder set on the content wins in
    # both modes. Read at paint, so a mode flip repaints it.
    @contentEditingFill = @panel
    # a FOLDER WINDOW's panel (FolderPanelWdgt, read as it paints): its fill. It has no border, and
    # neither has the viewport it scrolls in (FolderWindowWdgt dresses it in folderViewportStroke,
    # none): the window's frame and its strip's rule are its lines.
    @folderPanelFill = @paper
    @folderViewportStroke = undefined

    # a PLOT (the example plots, GraphsPlotsChartsWdgt's family and Example3DPlotWdgt): its AREA, the
    # box each drawPlot clears before drawing its content ...
    @plotBackgroundFill = @paper
    # ... the 1 px BOX it draws round that area (GraphsPlotsChartsWdgt.drawBoundingBox): along its
    # top and its right inside a plot with axes, whose axes stand along the other two, all round
    # otherwise ...
    @plotFrameStroke = @line
    # ... the SURROUND a plot with axes stands its plot and its axes on (PlotWithAxesWdgt, read as it
    # paints) ...
    @plotSurroundFill = @paper
    # ... and the AXES (AxisWdgt, applied at every arrange of the axis): the ink of an axis's line and
    # ticks, and of its tick labels. A plot's series, marks and meshes keep their own colours: they
    # are its content.
    @plotAxisInk = @muted2
    @plotAxisLabelText = @muted2
    # ... and the GROUND GRID a 3D plot draws under its mesh (Example3DPlotWdgt.drawPlot, read as it
    # paints, at the mesh's alpha): the plot's frame of reference, as a 2D plot's axes are.
    @plotGroundGridInk = @muted2

    # FIZZYTILES (FridgeMagnetsWdgt), each surface read as it is painted. Its PANES, four bordered
    # boxes 5 px apart, each its own surface: the fridge -- "Drag tiles here", where the program is
    # laid out (FridgeWdgt) -- and the tiles bin the magnets are taken from (MagnetsBoxWdgt), each a
    # fill and a 1 px border; the 3D output pane's border (FridgeMagnets3DCanvasWdgt: its raster is
    # content); and the code pane's background and 1 px border (FizzytilesCodeWdgt: its text is in
    # the code role, fonts.code and codeText, codePanePadding in from its edges) ...
    @fizzytilesFridgeFill = @paper
    @fizzytilesFridgeStroke = @line
    @fizzytilesTilesBinFill = @paper
    @fizzytilesTilesBinStroke = @line
    @fizzytiles3DPaneStroke = @line
    @fizzytilesCodePaneFill = @paper
    @fizzytilesCodePaneStroke = @line
    # ... the ink of the CAPTION over each pane, in fonts.fizzytilesCaption between its header-line
    # rules ...
    @fizzytilesCaptionText = @muted2
    # ... and a MAGNET (MagnetWdgt, painted by MagnetAppearance), a tile in the button's look
    # (visual-design-system §4.3) over its whole box, rounded at magnetCornerRadius: its fill and
    # 1 px border at rest, its fill hovered (its border stays magnetStroke), its fill and darker
    # border pressed, and the ink of its label, a code token in fonts.code.
    @magnetFill = @paper
    @magnetStroke = @line
    @magnetHoverFill = @desk
    @magnetPressFill = @chrome
    @magnetPressStroke = @frame
    @magnetText = @ink

    # the colour an IconWdgt built without one takes (a toolbar's glyphs take toolbarGlyph instead),
    # and the ink a fanout and its pins paint their art in while no colour is set on them, read as
    # they paint (FanoutAppearance, FanoutPinAppearance).
    @iconInk = Color.create 37, 37, 37
    # the outline colour icon paint code strokes and fills with (IconAppearance._outlineColorString).
    # Readers take its string through Color.toString, which computes it once per Color and keeps it.
    @iconOutline = Color.create 244, 243, 244
    # the PAPER of an icon drawn in the design's style (SizeAwareIconAppearance._usePaper): the light
    # fill of its interiors, inside its ink, with no halo envelope around the icon -- the surface the
    # icon stands on (a desktop icon's paper tile) is its ground. An icon in the older style keeps
    # iconOutline for its halo and interiors.
    @iconPaper = @paper

    # ---- FONT ROLES ------------------------------------------------------------------------
    # Each role is {family, size, bold}, holding what its surface renders with. A surface hands its
    # whole role to the text it builds (StringWdgt's `fontRole` option, also taken by
    # LabelButtonWdgt, StringFieldWdgt and TextAreaWdgt), which renders with all three members; an explicit
    # fontName / fontSize / bold beside the role overrides that one member. Weights map onto the
    # bold flag: the draft's 600 is bold, 500 is regular. A role may also carry `lineHeight`, the
    # height of its text's line box AT THE ROLE'S SIZE (StringWdgt.linePitch scales it with the
    # font's em box, fontHeight, from that size to any other); a role without it stacks its lines at
    # the font's em box, ceil(1.2 x size). A role may also carry `italic`, which an explicit `italic`
    # option overrides the same way.
    @fonts =
      # a menu row's label (a MenuItemWdgt in a menu or a prompt, or one standing on its own)
      menuRow: {family: "Arial, sans-serif", size: 15, bold: false}
      # a plain list row's label (a MenuItemWdgt in a plain ListWdgt), a menu row's size
      listRow: {family: "Arial, sans-serif", size: 15, bold: false}
      # a member row's name (MemberRowWdgt: an inspector's member list, MemberListWdgt), in mono ...
      memberName: {family: StringWdgt::monoFontStack, size: 13, bold: false}
      # ... and its kind tag ("fn", "var"), the draft's weight 600
      memberKindTag: {family: "Arial, sans-serif", size: 10, bold: true}
      # a pop-up's header title
      menuHeader: {family: "Arial, sans-serif", size: 11, bold: false}
      # a window's title, in its strip
      windowTitle: {family: "Arial, sans-serif", size: 13, bold: false}
      # the FOCUSED window's title, in its strip: the weight its look names (FrameWdgt._frameLook);
      # every window's title, focused or not, is FIT in this weight (the look's titleFitBold), so a
      # focus flip never changes which characters a title shows
      focusedWindowTitle: {family: "Arial, sans-serif", size: 13, bold: true}
      # the small chrome labels: a text button's face (a toggle's included), the save /
      # save + close labels, an inspector's title and a member list's cut notice, a patch
      # node's field labels
      buttonLabel: {family: "Arial, sans-serif", size: 12, bold: false}
      # every StringWdgt / TextWdgt built without a role
      defaultText: {family: "Arial, sans-serif", size: 13, bold: false}
      # a tooltip's text, each line on the draft's 16 px line box
      tooltip: {family: "Arial, sans-serif", size: 12, bold: false, lineHeight: 16}
      # a speech bubble's text (set in italic by the bubble itself)
      speechBubble: {family: "Arial, sans-serif", size: 12, bold: false}
      # the entry field of a prompt (its family is also the family of any StringFieldWdgt built
      # without a role). The prompt family is a TARGET family (G3): its text scales with the menu
      # text.
      prompt: {family: "sans-serif", size: 14, bold: false}
      # a desktop icon's caption, each line on the draft's 16 px line box: the plate's line height,
      # which the icon's height takes for a plate of the most lines (desktopIconHeight)
      desktopCaption: {family: "Arial, sans-serif", size: 12, bold: false, lineHeight: 16}
      # the text of a CODE PANE, in mono -- source code: a member editor's code pane, a script's
      # and a code prompt's editor -- and of the mono text panels: a console's, an error log's and a
      # patch node's text boxes. Its lines stand on the draft's 18 px line boxes, source code's line
      # height.
      code: {family: StringWdgt::monoFontStack, size: 12, bold: false, lineHeight: 18}
      # a DOCUMENT's text: every paragraph a document builds (DocumentViewportWdgt.getNormalParagraph),
      # in the documentText ink. A title or heading set at its own size keeps this line height
      # scaled with its em box (22 px text stands on 33 px lines).
      document: {family: "Arial, sans-serif", size: 15, bold: false, lineHeight: 22}
      # a spreadsheet cell's text (CellWdgt): its value at rest and the text typed into its editor,
      # one role so the two align. The size is the sheet's at 100%: its zoom multiplies it
      # (SimpleSpreadsheetWdgt._cellFontRole), and a cell's format may set its own.
      spreadsheetCell: {family: "Arial, sans-serif", size: 16, bold: false}
      # a spreadsheet header's letter or number, at 100% (the zoom multiplies it: headerFontRole)
      spreadsheetHeader: {family: "Arial, sans-serif", size: 16, bold: false}
      # the spreadsheet's formula bar (SheetFormulaBarWdgt): the address and the source, the cells'
      # size at 100%; chrome, so it does not zoom
      spreadsheetFormulaBar: {family: "Arial, sans-serif", size: 16, bold: false}
      # the CAPTION over each Fizzytiles pane ("Drag tiles here", "Tiles bin", ...), in the 15 px band
      # FridgeMagnetsWdgt lays it in: its em box, ceil(1.2 x size), must fit that band, or the
      # caption crops to nothing -- 12 px is the largest size that does
      fizzytilesCaption: {family: "Arial, sans-serif", size: 12, bold: false}
      # the TYPED FACES of the text tools (TypedFaceIconAppearance): the bold tool's "B", the italic
      # tool's "I" and the format-as-code tool's "</>", each at its size in a tool cell
      # (toolThumbnailSize); a face in any other box scales with the box. Each family names the
      # literal family first and ends in the generic one, so the native canvas resolves the literal
      # family and SWCanvas maps the stack onto the same atlas family (it maps by the generic word:
      # a bare "Times New Roman" would map to Arial).
      boldToolFace: {family: '"Times New Roman", serif', size: 20, bold: true}
      italicToolFace: {family: '"Times New Roman", serif', size: 20, bold: false, italic: true}
      codeToolFace: {family: '"Courier New", monospace', size: 15, bold: false}
      # the sheet toolbar's decimals tools' ".0" / ".00" (FewerDecimals / MoreDecimalsIconAppearance):
      # the code face's family, a step bolder and bigger so the dots read beside B and I
      decimalsToolFace: {family: '"Courier New", monospace', size: 17, bold: true}
      # the NUMBER on a variant's tool cell, the "2" of "spray 2" (ToolVariantNumberWdgt), typed in the
      # cell's lower-right corner at this size whatever the cell's: 11 px is the smallest bold that
      # types bold on SWCanvas (10 px bold types as thin as regular)
      toolVariantNumber: {family: 'Arial, sans-serif', size: 11, bold: true}

    # ---- METRICS ---------------------------------------------------------------------------
    # Chrome geometry (program ruling G2): a handle's side, its plate's rounding and its glyph
    # squares, a frame grip's side and inset, the bar button's hit box, a frame's border, its strip's
    # rule and its body margin, the glyphs inset within a bar button's box, a menu row's glyph
    # box, the minimum height a menu row takes, a menu row's and a list row's side inset and
    # icon gap, a menu row's plate rounding and its chevron's and tick's glyph squares and gaps, a
    # plain list row's height and plate, a member row's height, selection plate and horizontal
    # rhythm, a pop-up group divider's band, the corner
    # rounding of a window's, a card's and a pop-up's body and of the speech bubble, a tooltip
    # plate's rounding and padding, a pop-up's
    # content padding and its header's rule and title inset, a plain or member list rows-panel's
    # padding, a scroll
    # indicator's fat and thin widths and the thin one's clearance from its edge and inset from
    # its side's ends, a toolbar grid's cell
    # side / inter-cell gap / outer margin / row count, a tool cell's rounding and the overflow
    # chevron's glyph square, a text field's rounding, a button's height, paddings and rounding,
    # a toggle's height, padding and rounding, a Fizzytiles
    # magnet's rounding, the least side of a chrome target, a footer band's height, rule, inset and
    # button gap, and an inspector's bands: their rule's width, its header band's
    # height, inset and gap, a member list's toggles band's height, inset and gap, its browser's trail
    # chevron's glyph square, a list's verb buttons' mark square, and a member
    # editor's least width, a code pane's padding, the text caret's width and the gap it stands after
    # its slot, the drop outline's and the selection outline's widths, a document's item spacing and
    # its text items' rounding and padding, and a desktop icon's tile, glyph, plate and cell (all
    # from one knob, desktopIconTile), the icon grid's gaps and origin, the bin's corner insets, the
    # rows a folder window opens showing, and the desktop clock's side and corner insets. Each chrome
    # layout site reads the matching
    # name here; no chrome dimension lives as a literal in a layout method.
    #   ONE geometry serves mouse and finger alike (program ruling G1), so every value is set
    # here, once, at construction: there is no per-device redraw to switch between, and no
    # boot-time styling pass rewriting a dozen of them on one kind of page.

    # the height a frame's title text STANDS IN at until its title piece exists (a frame derives
    # its strip in its constructor, before the piece is built): the line height of the window
    # title's 13 px. A pop-up header stands in at it too: its band is floored at menuRowHeight, far
    # above either title's line. Once the piece exists, every strip reads the piece's own height
    # instead -- a window's centres its title by it.
    @titleBarTextHeight = 16

    # the side of a plain HANDLE (HandleWdgt: a halo's resize / move / rotate handles, a demo
    # handle). A handle is a TARGET (G3) drawn as big as it is: its plate
    # covers its whole square, and its whole square is what a pointer hits, the corner resizer's
    # included, so there is one dial and no invisible band. The same side is the side of a text's
    # corner triangle badges and the pen demo's arrow unit. A frame's own resizer is its grip, sized
    # by frameGripSize below, never by this.
    @handleSize = 44
    # ... the rounding of a handle's plate (HandleAppearance), and the side of the glyph square
    # centred on it: the arrows' (the four-way arrow of the move handle, the double arrows of the
    # horizontal and vertical resizers), the rotate handle's curled-arrows square, and the corner
    # resizer's grip strokes.
    @handlePlateRadius = 6
    @handleArrowGlyphSize = 24
    @handleRotateGlyphSize = 28
    @handleCornerGlyphSize = 28
    # the LAYOUT CHROME at the sizes its boxes keep: its plate's rounding (a box narrower than twice it
    # rounds at half its short side, Appearance._plateRadius) -- an adder's and a spacer's whole plate
    # (LayoutChromeAppearance), a split button's free corners (SplitPieceAppearance) -- the side of
    # the glyph square centred on an adder's or a spacer's plate -- an adder's plus in a division's
    # strip and in a content stack's drop slot (PlusIconAppearance), a spacer's double arrow -- and a
    # split adjuster's thickness across the split (StackElementsSizeAdjustingWdgt's box, both sides)
    # and the most grip dots it shows along its long side (as many as fit across: two at this
    # thickness). An adjuster's grip dots keep layoutChromeGripDotsInset in from its edges, so no dot
    # touches an edge however thin the divider is squeezed. An inspector's split button, the TAB
    # joining the adjuster before its inspector (SplitGripWdgt), is splitButtonWidth along the
    # adjuster's axis and minimumTargetSize across it (beside a column divider 32 wide and 44 tall,
    # turned under the divider above a browser's body 44 wide and 32 tall) -- the piece the two make is
    # the target's side along the axis at the header -- and its face is a field of the adjuster's own
    # dots, at most splitButtonGripDots each way.
    @layoutChromePlateRadius = 6
    @layoutChromeGripDotsInset = 2
    @layoutAdderGlyphSize = 9
    @layoutDropSlotGlyphSize = 14
    @layoutSpacerGlyphSize = 24
    @layoutAdjusterThickness = 12
    @layoutAdjusterGripDotsAlong = 4
    @splitButtonWidth = 32
    @splitButtonGripDots = 4
    # a frame's resize GRIP (FrameGripWdgt, the draft's three-stroke grip): the side of its square,
    # which is also its whole hit area, and how far in from the corner of the frame's CONTENT area
    # (inside its border) the square sits. The GRIP STRIP holds it, its inset on either side of it, and
    # takes that thickness out of the window's body along the edge opposite its bar -- the bottom under
    # a bar across the top, the right beside a bar down the left (FrameWdgt._gripStripSide) -- so a grip
    # never lies over the window's content or over the grip of a window nested in it.
    @frameGripSize = 36
    @frameGripInset = 3
    @frameGripStripThickness = 2 * @frameGripInset + @frameGripSize
    # a spreadsheet's FORMULA BAR (SheetFormulaBarWdgt): its height, the 44 rule's — it is the
    # chrome a finger edits a cell through — and it does not zoom
    @spreadsheetFormulaBarHeight = 44
    # the FAT (hovered) width of a scroll indicator -- see scrollIndicatorThickness below for the
    # thin resting width.
    @scrollBarsThickness = 12

    # a frame bar's button (close / collapse) is a barIconSize square; its glyph paints centred
    # within that square at barControlGlyphSize (the close cross, the collapse minus, the uncollapse
    # plus). Two dials, never one (G3): a touch target and the mark inside it scale differently, so
    # the bar strip is sized for the finger while the ink stays the size the eye wants.
    @barIconSize = 44
    @barControlGlyphSize = 14
    # the strip's trailing edit-mode toggle: one target barToggleBoxLength along the strip and
    # barIconSize across it, holding a pill-shaped track with a knob inset inside it (the knob's
    # thickness follows from the track's), an icon at barToggleGlyphSize at each end of the knob's
    # travel, and the time a press's slide takes. Lengths run along the strip and thicknesses across
    # it, whichever way the strip runs (EditModeToggleAppearance lays itself along its box).
    @barToggleBoxLength = 80
    @barToggleTrackLength = 64
    @barToggleTrackThickness = 28
    @barToggleKnobLength = 30
    @barToggleKnobInset = 2
    @barToggleGlyphSize = 16
    @barToggleSlideMs = 160
    # the glyph box a menu row shows its icon in (MenuItemWdgt), and so the box a picture taken
    # for a row is fitted into (InertIconHolderWdgt, the overflow chevron's tool miniatures).
    @menuRowGlyphSize = 24
    # the width of the BORDER a body strokes along its outline -- a panel's, a viewport's, a
    # button's, a card's: the ring its 1 px line occupies inside the body's edge, one logical pixel
    # at every dpr (the hairline RectangularAppearance._paintBorder and BoxyAppearance stroke).
    # What a viewport shows keeps clear of it where the viewport paints one over its own edge
    # (ScrollIndicatorHostWdgt._borderWidthOverMyEdge): its thin indicators, and the caret it follows.
    @borderWidth = 1
    # the width of a frame's BORDER: the ring its 1 px outline occupies along its edges (the crisp
    # hairline BoxyAppearance strokes over the frame's content). The frame's strip, its payload and
    # its docked bands all lie INSIDE it, so it is also how far a strip's pieces and background sit
    # in from the frame's outer edge, and how far in a payload starts where no strip runs
    # (FrameWdgt._barSpec, FrameWdgt._chromePadding).
    @frameBorderWidth = 1
    # the width of the RULE a frame's strip draws along its content-facing edge, inside its own
    # thickness: a strip is the border it spans, its barIconSize targets, then this rule.
    @barRuleWidth = 1
    # a frame STRIP's whole thickness, measured from the frame's outer edge: the border it spans, its
    # row of barIconSize targets and its rule (FrameWdgt._barSpec). A collapsed band is exactly this
    # thick, so a band no thicker than this frees nothing by collapsing and its strip offers no
    # collapse piece (FrameWdgt._offersCollapse).
    @barStripThickness = @frameBorderWidth + @barIconSize + @barRuleWidth
    # the house's GRIP DOTS, the mark for "hold here and drag" (Appearance._paintGripDots): square
    # dots gripDotSize a side on a gripDotPitch, as many as fit their field, the field centred, none
    # on an axis too short for one. A band's strip shows them where it shows no piece and no title
    # (FrameStripAppearance), kept barGripMarkInset (the strip's own) in from its plate (its box less
    # its rule) on both axes; a split adjuster shows them along its length, and the split button that
    # joins it a field of them across the piece the two make (SplitPieceAppearance).
    @gripDotSize = 2
    @gripDotPitch = 6
    @barGripMarkInset = 12
    # the margin a frame's PANE payload keeps INSIDE its body's edges -- the border's inner edge, the
    # strip's rule, a docked band -- which is also the gap between a docked band and the payload. At
    # zero the payload lies flush against every one of them (an inspector, a folder, a code area: a
    # pane whose edges are its window's own lines). A payload its window keeps ROOM round keeps
    # windowPageGutter instead (below).
    @frameBodyMargin = 0
    # the ROOM a window keeps round a payload whose class asks for it -- every PAGE (a payload declaring
    # wantsWindowPageGutter: a sheet, a canvas, a board) and every Maker's scrolling pane (a payload
    # declaring wantsWindowRoom: Docs' document, Draw's drawing area) -- in place of frameBodyMargin:
    # the payload stands this far in from every inner edge of the window's body and this far from each
    # docked band, so every Maker's content stands clear of its toolbars and its window's lines alike.
    # Read at every measure and arrange of the window (FrameWdgt._bodyMargin), never copied into it.
    # A band stands the larger of this and dockedBandInset in from the body's edges, so room no wider
    # than that inset moves no band.
    @windowPageGutter = 8
    # how far a DOCKED BAND (a frame in one of a host's four edge slots) stands in from the host's
    # body on its three OUTER sides -- past the border's inner edge or the strip's rule -- unless the
    # host's body margin is wider, which then sets it (FrameWdgt._dockedBandInset), while its fourth
    # side, the one toward the payload, keeps the body margin alone. A left or right band spans the
    # payload's height less what this adds past the margin at each end, so where it meets a top or
    # bottom band the two stand as far apart as a band stands in from the body. Every docked band
    # keeps it, a frame a user docks included; nothing else reads it (a payload's own margin is
    # frameBodyMargin's or windowPageGutter's).
    @dockedBandInset = 8

    # the MINIMUM height a menu row takes, and the floor under a pop-up's title strip (a title is a
    # tap-to-pin target, ruling C3). A row whose label is taller keeps its label's height, and the
    # label sits centred in whichever height wins. A row is a tap target (G5). A plain list row's
    # least height is listRowHeight, a member row's height memberRowHeight.
    @menuRowHeight = 44
    # a MENU row's horizontal rhythm: the inset it keeps at each side (whatever it shows first --
    # its tick column, its icon's glyph box, or its label -- starts this far in, and whatever it
    # shows last -- its label, or its submenu chevron's ink -- ends this far short of its right
    # edge), and, in a row carrying an icon, the gap between the glyph box and the label ...
    @menuRowSideInset = 10
    @menuRowIconGap = 4
    # ... the rounding of the plate it wears while hovered or pressed (the draft's control
    # radius) ...
    @menuRowPlateRadius = 6
    # ... and its two INDICATORS (MenuItemWdgt). The submenu CHEVRON: the side of its glyph square
    # (the draft's 16 px ›), and the least gap between the end of the label and the start of the
    # chevron's ink. The INK, not the square, is what ends menuRowSideInset short of the row's right
    # edge, so the square overhangs into that inset. The TICK: the side of its glyph square, which
    # starts at the side inset in a leading column that every row of a ticking menu reserves, and
    # the gap between that square and the label. The tick's ink ends a pixel inside its square
    # (TickIconAppearance at 14 px: ink columns 1..12), so the gap the eye reads is one more than
    # this -- between the icon gap and the chevron gap.
    @menuRowChevronSize = 16
    @menuRowChevronGap = 8
    @menuRowTickSize = 14
    @menuRowTickGap = 6
    # a plain LIST row (a MenuItemWdgt in a plain list; the draft's §7.1 list, as a member row): its
    # LEAST height -- its list's row pitch too, since its rows stack flush, no layout gap opening a
    # dead zone between two targets (ruling G5); a row whose label is taller keeps its label's
    # height -- and the PLATE it wears hovered and selected, drawn from its top: its height and its
    # rounding (the draft's 40 px list row at radius 6; the 2 px under it are the draft's gap between
    # two rows). Its label, and whatever else it shows, is centred down that plate, while the label
    # fits on it ...
    @listRowHeight = 42
    @listRowPlateHeight = 40
    @listRowPlateRadius = 6
    # ... and its horizontal rhythm: the inset at each of its sides (a member row's) and, in a row
    # carrying an icon, the gap between the glyph box and the label.
    @listRowSideInset = 8
    @listRowIconGap = 4
    # a MEMBER row (MemberRowWdgt): its height -- its list's row pitch too, since member rows stack
    # flush, no layout gap opening a dead zone between two targets (ruling G5) -- and the selection
    # PLATE drawn from its top: its height and its rounding (the draft's 40 px list row at radius 6;
    # the 2 px under it are the draft's gap between two rows) ...
    @memberRowHeight = 42
    @memberRowPlateHeight = 40
    @memberRowPlateRadius = 6
    # ... its horizontal rhythm: the inset at each of its sides (its kind tag starts this far in, its
    # name ends this far short of its right edge), the column its kind tag stands in, and the gap
    # between that column and its name ...
    @memberRowSideInset = 8
    @memberRowTagColumnWidth = 18
    @memberRowTagGap = 8
    # a pop-up's group DIVIDER (DividerWdgt): its band is this gap, its rule, then this gap again
    # -- the draft's group padding above and below a 1 px rule.
    @menuDividerGap = 4
    @menuDividerRuleWidth = 1

    # the body rounding of a pop-up, a menu or a prompt, titled or not (a flat look,
    # PreferencesAndSettings.isFlat, takes none): the radius of the outline it strokes over its
    # content and clips its children to.
    @menuCornerRadius = 10
    # the body rounding of a window, and of a card (a nested frame or a docked band): the radius
    # of the outline the frame strokes over its content and clips its children to.
    @windowCornerRadius = 8
    @cardCornerRadius = 6
    # a tooltip's PLATE (the draft's label plate): its rounding, and its padding at each side of
    # its contents and above and below them, each when its opener names none (each line of its text
    # stands on its own line box, the tooltip font role's) ...
    @tooltipCornerRadius = 8
    @tooltipHorizontalPadding = 7
    @tooltipVerticalPadding = 1
    # ... and the speech bubble's rounding.
    @speechBubbleCornerRadius = 6
    # a pop-up's CONTENT BOX (a menu's or a prompt's): how far in from its border, and below its
    # header's rule, its rows panel lays its rows and editors out, on every side. The header band
    # spans that same content width, so it stops this far in from the border at both ends. The
    # sides and the top and bottom are ONE number because a rows panel's padding is one uniform
    # knob (VerticalStackPanelWdgt.padding).
    @menuContentPadding = 4
    # a pop-up header's own rule, the band's bottom edge: its thickness ...
    @menuHeaderRuleWidth = 1
    # ... and how far into the band the header's title text starts.
    @menuHeaderTitleInset = 10
    # the padding a plain LIST's rows panel keeps around its flush-stacked rows, the draft's 4 px list
    # padding (a pop-up's rows panel keeps menuContentPadding instead) ...
    @listRowsPanelPadding = 4
    # ... and a MEMBER list's (the draft's 4 px list padding too).
    @memberRowsPanelPadding = 4

    # a toolbar grid's thumbnail CELL: its side, and the least gap between two cells, which is
    # what decides how many cells a strip shows; toolRows is a toolbar's OWN depth in cells -- the
    # rows its strip lays out before the remainder goes behind the overflow chevron -- where its
    # class states none (ToolbarWdgt.depthInCells: the paint toolbox states two): the depth it
    # floats at when its window hugs it and docks at when its Maker frames it fresh. A toolbar
    # that arrives at a band from somewhere docks at the depth it stood at instead, which the band
    # records (EdgeDockLayoutSpec.depthInCells). A thumbnail is a target (G3), and a strip is ONE
    # row by default, as a tablet toolbar is.
    @toolThumbnailSize = 44
    @toolInternalPadding = 6
    # the grid's padding, ALONG the strip only: the side padding before its first slot and after
    # its last, with whatever run is left between them shared evenly between the cells
    # (space-between). ACROSS it the grid has none: a one-row strip is one cell deep, 44, so its
    # band is 46 with the card's two border lines -- a strip's thickness (barStripThickness), so a
    # one-row band of any kind lines up with the strips on every side, and a deeper band is whole
    # cells deeper (two cells, 94, a 96 band).
    @toolAlongPadding = 8
    @toolRows = 1
    # the side of a tool's MARK BOX: the square a tool's PICTURE stands in, centred in its cell,
    # while the cell stays the 44 target (G3; GlassBoxBottomWdgt._reLayoutSelf). The 6 px it leaves
    # around a picture is the margin a picture keeps from the band's border, the grid having no
    # padding across the strip.
    @toolMarkSize = 32
    # (a docked strip's own cross-axis extent is no constant: it DERIVES from the dials above and
    # the strip's depth in cells -- ToolPanelWdgt.naturalGridCrossExtent, the same arithmetic that
    # hugs a floating toolbar around its cells -- and is read at every measure, so a band is laid
    # out in the theme of the world that lays it out.)
    # the rounding of a TOOL CELL (GlassBoxBottomWdgt), of the plate its state paints and of the
    # outline its tool is cut to (the draft's control radius), which the overflow chevron's plate
    # takes too ...
    @toolCellCornerRadius = 6
    # ... and the side of the overflow chevron's glyph square, centred in its cell-sized box (the
    # draft's 16 px »).
    @toolOverflowGlyphSize = 16

    # The overlay scroll INDICATOR's thin resting width (program ruling G4); a hovered indicator
    # fattens to scrollBarsThickness instead, which is why that dial is the FAT width. An
    # indicator rests THIN and untouchable for as long as its pane overflows, and is absent when
    # it does not: visibility is a derivation from overflow, on no clock at all.
    @scrollIndicatorThickness = 4
    # how far a THIN indicator stands clear of the line at its viewport's edge: the border the
    # viewport paints over its edge, or the edge itself where it paints none
    # (ScrollIndicatorHostWdgt._indicatorEdgeInset). A fat indicator lies flush, since its bar is the band the
    # hover pass watches and every press aims into.
    @scrollIndicatorEdgeClearance = 1
    # how far a THIN indicator stops short of each end of its side
    # (ScrollIndicatorHostWdgt._indicatorEndInsetFor); a fat one is not shortened.
    @scrollIndicatorEndInset = 3

    # a prompt's input slider's CROSS axis, i.e. the thumb you drag: a TARGET (G3), like the
    # prompt text it sits under.
    @prompterSliderSize = 44

    # a one-line text-entry FIELD (StringFieldWdgt, StringFieldAppearance): the rounding of its well.
    # Its size is the field's own (as wide as its text or its builder's least width, 18 tall).
    @textFieldCornerRadius = 6

    # a BUTTON (SimpleButtonWdgt) whose face is a line of text: the height it takes, its horizontal
    # padding at each side of the label (a primary action's is wider), and the rounding of its box.
    # Its width is the label, that padding at each side and its 1 px border at each side
    # (SimpleButtonWdgt.preferredExtent). A button whose face is a drawn MARK has no label to
    # measure: it is that height tall, as wide as it is tall but never narrower than a chrome target
    # (minimumTargetSize, below), 44 x 36.
    @buttonHeight = 36
    @buttonPaddingX = 14
    @primaryButtonPaddingX = 18
    @buttonCornerRadius = 6
    # a TOGGLE (LabelledToggleWdgt): the height it takes, its horizontal padding at each side of its
    # label, and the rounding of its box. Its width is the label, that padding at each side and its
    # 1 px border at each side (LabelledToggleWdgt.preferredExtent).
    @toggleHeight = 36
    @togglePaddingX = 12
    @toggleCornerRadius = 6
    # a Fizzytiles MAGNET (MagnetAppearance): the rounding of its box, the draft's control radius.
    # Its box is content's size, not a chrome target's (a word tile, Widget's default 50 x 40).
    @magnetCornerRadius = 6
    # the least side of a chrome TARGET (the 44 rule, visual-design-system §4.2): a button or a toggle
    # is never narrower than this, and a row holding smaller controls is never shorter (a prompt's row
    # of buttons, PromptButtonsRowWdgt).
    @minimumTargetSize = 44

    # a FOOTER BAND, the row of buttons a window's content ends in (FooterBandLayout: a code
    # prompt's, a script's, a console's, an error log's, a member editor's, a bin's), and the two
    # bands of buttons that are BandWdgts at its metrics, no footer layout's: a member list's VERBS
    # (ListVerbsBandWdgt, its buttons faced with drawn marks) and an inspector browser's TRAIL (its
    # buttons faced with text, at the top of the browser, its rule along its bottom): its
    # height, its rule included, and that rule's thickness (a seam its host owns,
    # visual-design-system §4.1) ...
    @footerBandHeight = 52
    @footerRuleWidth = 1
    # ... and how far in from the band's left edge its left group starts and from its right edge its
    # right group ends, and the gap between two buttons of a group (and between two buttons of a
    # prompt's row, PromptButtonsRowWdgt). A window's grip asks the band for nothing: it lies in the
    # grip strip, below the band.
    @footerInset = 12
    @footerGap = 8

    # an INSPECTOR's bands (BandWdgt: a row of controls at their own sizes, centred down the band):
    # the width of the RULE a band draws inside its height, along its bottom (an inspector's header and
    # its chooser band, a member list's toggles band, an inspector browser's trail) or its top (the
    # cut-notice band a member list or an object list shows, and a member list's verbs band, which is
    # footerBandHeight tall and keeps footerInset and footerGap, above, as the trail does) ...
    @inspectorRuleWidth = 1
    # ... the side of the glyph square of the CHEVRON between two levels of an inspector browser's trail
    # (MenuRowIndicatorWdgt): 12, so its ink, about 10 px tall, is about as tall as the buttons'
    # capitals beside it; the trail stands that INK footerGap clear of each button
    # (ChevronRightIconAppearance.inkSpanX: [4, 9) of 12, so the gaps beside its square are 4 and 5) ...
    @inspectorTrailChevronSize = 12
    # ... the side of the glyph square of the MARK a list's verb button wears (ListVerbsBandWdgt: the
    # plus, the two sheets, the text cursor, the bin outline), centred in its 44 x 36 button: 16, 14 px
    # clear of the button's sides and 10 of its top and bottom; and at 16 the plus's bars are the control
    # glyph's line (2 logical px: 2 at dpr 1, 4 at dpr 2) that the three marks beside it are drawn on,
    # at both densities ...
    @inspectorVerbMarkSize = 16
    # ... an inspector's HEADER band (InspectorWdgt): its height, its rule included, a chrome target's
    # (the split button stands in it whole); how far in from its left edge its title starts, which is
    # also how far short of its right edge its class button ends, and how tall the cut-notice band a
    # member list or an object list shows stands and how far in its notice starts (both build it by
    # one routine, MemberListWdgt.cutNoticeBandFor); and the gap between the split button
    # and the title, where an inspector a splitter stands before opens with one ...
    @inspectorHeaderHeight = 44
    @inspectorHeaderInset = 12
    @inspectorHeaderGap = 8
    # ... a band of TOGGLES -- a member list's filter band (MemberListWdgt) and an inspector's chooser
    # band (InspectorWdgt): its height, how far in from its left edge its first toggle starts, and the
    # gap between two toggles ...
    @toggleBandHeight = 48
    @toggleBandInset = 12
    @toggleBandGap = 8
    # ... the least width of a member editor (MemberEditorWdgt), its code area's floor: in a row of
    # inspectors an editor with one button would derive almost no width of its own ...
    @inspectorEditorLeastWidth = 280
    # ... and the width a VALUE's list desires (ObjectListWdgt: the packages' list, a package's list of
    # classes), its inspector's one view, which no chooser band and no toggles band widen: one width,
    # never its labels', so the longest name widens no column, and a longer label is cut off with "…" in
    # its row.
    @inspectorValueListWidth = 236

    # a CODE PANE (a TextAreaWdgt in the code role, with fonts.code and codeText: a member editor's,
    # a script's, a code prompt's, a console's, an error log's; and Fizzytiles' code pane, a bordered
    # text): how far in from the pane's edges its text stands, on every side -- so a member editor's
    # code starts this far right of the splitter before its inspector and this far below its header's
    # rule, and Fizzytiles' stands this far in from its outer edge, clear of its 1 px border. A patch
    # node's text boxes keep their own.
    @codePanePadding = 12

    # the text CARET (CaretWdgt), one look for every caret: its width -- the draft's 2 px cursor,
    # which a caret keeps while a twentieth of its height is narrower, so it thickens only in text
    # whose em box passes 59 px -- and the gap it stands to the RIGHT of its slot's boundary, at
    # every slot, so it never covers the ink of the glyph before it. Its height is no metric: it is
    # the font's em box in its line (StringWdgt.caretBoxInLine).
    @caretWidth = 2
    @caretGap = 1

    # the DROP OUTLINE's width (Highlight.paintRecord): the ring a drag draws wholly inside the
    # box of the target its release reaches (a dock band's included), and of a target declining the
    # drop -- one width for both, so a target that changes state does not jump.
    @dropOutlineWidth = 2
    # the SELECTION OUTLINE's width (Widget._drawSelectionOverlay, painted with the drop outline's ring,
    # Highlight.paintRing): the ring an editor-focus selection draws wholly inside the
    # selected widget's box, its corners those the widget shows -- except the ring of a window's PAGE,
    # which its window paints outside the page, and the ring of a viewport's PLANE, which its viewport
    # paints outside the plane box (below).
    @selectionOutlineWidth = 2
    # ... and how far OUTSIDE the box it stands around such a ring is painted: around a page, in its
    # window's page gutter (FrameWdgt._paintPageSelectionRing), around a viewport's plane box, in the
    # viewport's margin (ViewportWdgt._drawSelectionOverlay), read as the ring is painted: this much
    # air between that box and the ring, then the ring, selectionOutlineWidth thick. Only a host whose
    # room around the box holds the ring (pageSelectionOutlineReach, below) paints it there, and the
    # selected widget then draws no ring of its own; a window whose gutter is narrower leaves the ring
    # inside that widget, a viewport whose margin is narrower paints it at its own box.
    @pageSelectionOutlineOffset = 2
    # ... and the ring's REACH past the box it stands around: that air, then the ring. Derived, so the
    # two painters of such a ring (a window in its page gutter, a viewport in its margin) and the test
    # each makes that its room holds the ring read one number.
    @pageSelectionOutlineReach = @pageSelectionOutlineOffset + @selectionOutlineWidth

    # a DOCUMENT's items (its paragraphs and whatever is dropped in among them): how far apart they
    # stand (the gap of the document's stack), and how far in from the document's own edges: the
    # margin its viewport keeps around its plane (ViewportWdgt.planeMargin), its stack's inset
    # agreeing (DocumentViewportWdgt._takeItemSpacing, read at every arrange), in a window as bare on
    # the desk. The stack sample keeps the stack's own.
    @documentItemSpacing = 8
    # ... and the ITEM SHAPE a document dresses the texts on its page in
    # (DocumentViewportWdgt.itemShapeOfTextOnPlane, read at every ask): the rounding of the block
    # each one is filled as, and how far in its text stands from the block's sides and from its
    # top and bottom -- a one-line paragraph's block is its 22 px line plus 2 x 6 tall, and its text
    # wraps at the block's width less 2 x 10.
    @documentItemCornerRadius = 6
    @documentItemHorizontalPadding = 10
    @documentItemVerticalPadding = 6

    # a DRAWING's margin in its Drawings Maker's pane: how far in from the pane's plane its page stands,
    # on every side (the content padding ImageWdgt sets it into its DrawingViewportWdgt with), so the
    # margin scrolls with the drawing. The pane stands in its window's room (windowPageGutter) besides,
    # so a docked toolbar stands the two together from the drawing, and a fresh drawing fits its
    # window at the window's first size with no scroll bar (ImageWdgt.windowExtent).
    @drawingPaneMargin = 8

    # a DESKTOP ICON (WidgetHolderWithCaptionWdgt and its family, on the desktop and in a folder):
    # the draft's tile with its glyph, and its label plate below the tile, in a cell. THE KNOB is
    # the tile's side: the ONE size every desktop icon dimension derives from (the draft's 64) ...
    @desktopIconTile = 64
    # ... and what derives from it: the glyph square centred in the tile (40 at 64, 12 in from
    # each side of the tile), the tile's rounding (16 at 64), and the cell's width, the tile and 16
    # at each side of it ...
    @desktopIconGlyphSize = Math.round @desktopIconTile * 40 / 64
    @desktopIconTileRadius = Math.round @desktopIconTile / 4
    @desktopIconCellWidth = @desktopIconTile + 32
    # ... while these keep the draft's values whatever the knob: the padding above the tile and
    # below the plate, the gap between the tile and the plate, the plate's padding at each side of
    # its text and above and below it, its rounding, and the most lines a caption takes (a longer
    # one ends in "…") ...
    @desktopIconPadding = 6
    @desktopIconTilePlateGap = 6
    @desktopIconPlateHorizontalPadding = 7
    @desktopIconPlateVerticalPadding = 1
    @desktopIconPlateRadius = 8
    @desktopIconCaptionMaxLines = 2
    # ... so an icon is as tall as a plate of the most lines needs, whatever its own caption -- one
    # row pitch for every icon -- and its EXTENT is the cell by that height
    # (WidgetHolderWithCaptionWdgt.standardDesktopIconExtent). A caption line is as tall as its
    # font role's line box (fonts.desktopCaption.lineHeight: the caption is set at the role's size).
    captionLineHeight = @fonts.desktopCaption.lineHeight
    @desktopIconHeight = @desktopIconPadding + @desktopIconTile + @desktopIconTilePlateGap +
      (@desktopIconCaptionMaxLines * captionLineHeight + 2 * @desktopIconPlateVerticalPadding) +
      @desktopIconPadding
    @desktopIconExtent = new Point @desktopIconCellWidth, @desktopIconHeight
    # the width of the border a SELECTED icon's tile wears, in desktopIconTileSelectedStroke: a ring
    # wholly inside the tile, its corners the tile's (Highlight.paintRing, from
    # DesktopIconAppearance). Every other icon's tile keeps its 1 px border.
    @desktopIconTileSelectedStrokeWidth = 2
    # the ICON GRID a desktop and a folder panel lay their icons in (IconGridPanelWdgt.add): the gap
    # between two columns and between two rows, and where the first slot's top-left sits in the
    # panel. One set of numbers for both, and a folder window opens with this same margin past its
    # grid's last column and last row (IconGridPanelWdgt.extentShowingIconGrid).
    @desktopIconColumnGap = 8
    @desktopIconRowGap = 10
    @desktopIconGridOrigin = new Point 16, 14
    # the rows of its panel's icon grid a FOLDER WINDOW opens tall enough to show whole, with no
    # scroll bar (it opens as wide as the columns that grid lays in a row: FolderWindowWdgt).
    @folderWindowIconRows = 2
    # the BIN's icon (BinOpenerWdgt) in the desktop's bottom-right corner: its cell's right edge this
    # far in from the desktop's right edge -- on it, which keeps the whole cell inside the desktop
    # (the draft's spot, its tile 12 in from the edge, would put this cell's right edge past it) ...
    @desktopBinRightInset = 0
    # ... and its cell's bottom edge where the bottom of its ONE-line plate lies the draft's 29 above
    # the desktop's bottom: the cell keeps, below that plate, the room the other caption lines and
    # the bottom padding take in every icon.
    @desktopBinPlateBottomInset = 29
    oneLinePlateBottom = @desktopIconPadding + @desktopIconTile + @desktopIconTilePlateGap +
      captionLineHeight + 2 * @desktopIconPlateVerticalPadding
    @desktopBinBottomInset = @desktopBinPlateBottomInset - (@desktopIconHeight - oneLinePlateBottom)
    # an EMPTY icon's drop WELL (SimpleDropletAppearance, the placeholder an icon holder with no glyph
    # shows in its glyph square): its rounding, and the side of the plus centred on it, half that
    # glyph square (20 at the knob's 64).
    @dropletWellRadius = 6
    @dropletGlyphSize = Math.round @desktopIconGlyphSize / 2

    # the desktop's CLOCK (an AnalogClockWdgt, built by WorldWdgt.createDesktop) at the draft's spot:
    # the side of its square, and its corner knob's insets (AnalogClockWdgt.cornerSpec) -- its right
    # edge this far in from the desktop's right edge, and its top this far below the desktop's top.
    @desktopClockSize = 88
    @desktopClockRightInset = 15
    @desktopClockTopInset = 14

    # ---- SHADOWS ---------------------------------------------------------------------------
    # Each shadow is an offset (an integer-px Point, any direction: ShadowInfo) and an alpha.

    # the colour every shadow is cast in: the shadow pass fills a caster's silhouette with it.
    @shadowColor = Color.BLACK

    # the desktop shadow: the ONE shadow every object standing on the desktop casts at rest --
    # a window, a menu, a prompt, a tooltip, an icon, the clock. Every world child wears it
    # (Widget.addShadow's default, and FrameWdgt._frameLook's for a frame of either lifetime), and
    # so does an image taken with a forced shadow (Widget.fullImage).
    @desktopShadowOffset = new Point 2, 2
    @desktopShadowAlpha = 0.12
    # the FOCUSED window casts the desktop shadow at its offset and this alpha (FrameWdgt._frameLook;
    # a tilted window's transform island casts it for the window, TransformFrameWdgt.addShadow).
    @focusedWindowShadowAlpha = 0.16
    # the lift a widget takes while the pointer carries it: its own token, larger and fainter
    # than the desktop shadow, so a carried widget reads as picked up off the desk.
    @dragLiftShadowOffset = new Point 6, 6
    @dragLiftShadowAlpha = 0.1
