!zone CardIdentify
ID_MARK_COLOR = CL_YELLOW

; The 1351 right button is the port-1 UP line. Sample with the keyboard matrix
; disconnected, just like the left button. Only capture an edge, never draw
; from the IRQ. Logical coordinates already include mouse boundary clipping.
ReadRightButton lda $dc01
                and #1
                beq IdRightDown
                lda #0
                sta IsRBtnPressed
                rts
IdRightDown     lda IsRBtnPressed
                bne IdRightDone
                lda #1
                sta IsRBtnPressed
                sta bRBtnPress
                lda musposx
                sta RightClickX
                lda musposx+1
                sta RightClickX+1
                lda musposy
                sta RightClickY
IdRightDone     rts

; Called in MainLoop even when nothing else moves. The release restores the
; exact saved characters/colors, including a pre-existing blue move selection.
ProcessCardIdentify
                lda GameMode
                beq IdNormalMode
                lda #0
                sta bRBtnPress
                jmp ClearCardIdentify
IdNormalMode    php
                sei
                lda bRBtnPress
                beq IdNoPress
                lda #0
                sta bRBtnPress
                lda RightClickX
                sta PointerX
                lda RightClickX+1
                sta PointerXHi
                lda RightClickY
                sta IdMouseY
                plp
                lda IsRBtnPressed
                beq ClearCardIdentify
                jsr OnRBtnPress
                jmp IdCheckRelease
IdNoPress       plp
IdCheckRelease  lda IsRBtnPressed
                bne IdProcessDone
ClearCardIdentify
                ldx IdSavedCount
                beq IdProcessDone
IdRestoreColor  dex
                lda IdSavedLo,x
                sta $fd
                sta $fb
                lda IdSavedHi,x
                sta $fe
                sec
                sbc #($d8 - >SCRMEM)
                sta $fc
                lda IdSavedChar,x
                ldy #0
                sta ($fb),y
                lda IdSavedColor,x
                sta ($fd),y
                cpx #0
                bne IdRestoreColor
                stx IdSavedCount
IdProcessDone   rts

OnRBtnPress     jsr ClearCardIdentify
                jsr IdentifyPointerCard
                bcs IdClickedCard
                rts
IdClickedCard   sta IdCard
                lda IdPile
                sta IdClickedPile
                lda IdIndex
                sta IdClickedIndex
                ; Same rank and red/black color: suits 0/1 or suits 2/3.
                lda IdCard
                jsr GetSuitAndValue
                lda Suit
                and #1
                bne IdPreviousSuit
                lda IdCard
                clc
                adc #13
                bne IdFindPartner
IdPreviousSuit  lda IdCard
                sec
                sbc #13
IdFindPartner   sta IdWanted
                ldx #0
IdSearchPile    jsr GetPileInfo
                ldy #0
IdSearchCard    cpy PileLength
                bcs IdNextPile
                lda ($02),y
                cmp IdWanted
                beq IdPartnerFound
                iny
                bne IdSearchCard
IdNextPile      inx
                cpx #12
                bcc IdSearchPile
                ; Foundation tops are also displayed cards. Cards already
                ; collected below a foundation top have no displayed slot.
                ldx #0
IdSearchAce     lda Aces,x
                cmp IdWanted
                beq IdPartnerAce
                inx
                cpx #4
                bcc IdSearchAce
                jmp IdMarkClicked
IdPartnerAce    txa
                clc
                adc #12
                tax
                ldy #0
IdPartnerFound  stx IdPile
                sty IdIndex
                ; A prefix indicator contained in the clicked card's frame
                ; shares its top cap. Keep the clicked rank readable there.
                cpx IdClickedPile
                bne IdMarkPartner
                cpy IdOffset
                bcs IdMarkPartner
                lda IdClickedIndex
                cmp IdOffset
                beq IdMarkClicked
IdMarkPartner
                jsr MarkIdentifiedCard
IdMarkClicked   lda IdClickedPile
                sta IdPile
                lda IdClickedIndex
                sta IdIndex
                jmp MarkIdentifiedCard

; Unlike a move target, identification must hit an actual visible card.
; Exclude margins, empty columns, the collapsed blank strip, and the space
; below the last card. Return card in A, location in IdPile/IdIndex, C set.
IdentifyPointerCard
                jsr GetPointerColumn
                cmp #4
                bcc IdNoCard
                cmp #36
                bcs IdNoCard
                stx IdPile
                lda IdMouseY
                cmp #12
                bcc IdNoCard
                cmp #28
                bcc IdTopCard
                cmp #36
                bcc IdNoCard
                jsr GetIdPileLayout
                lda IdLength
                beq IdNoCard
                lda IdOffset
                bne IdHitNormal
                lda IdLength
                cmp #9
                bcc IdHitNormal
                lda IdMouseY
                cmp #147
                bcc IdHitNormal
                cmp #155
                bcc IdNoCard
                cmp #196
                bcs IdNoCard
                ldy IdLength
                dey
                jmp IdReadPileCard
IdNoCard        clc
                rts
IdTopCard       lda #0
                sta IdIndex
                cpx #4
                bcs IdTopAce
                lda PileLengths+8,x
                beq IdNoCard
                txa
                clc
                adc #8
                sta IdPile
                tax
                lda Repository-8,x
                sec
                rts
IdTopAce        txa
                clc
                adc #8
                sta IdPile
                lda Aces-4,x
                cmp #$ff
                beq IdNoCard
                sec
                rts
IdHitNormal     lda IdLength
                sec
                sbc IdOffset
                cmp #9
                bcc IdVisibleCount
                lda #8
IdVisibleCount  sta IdVisible
                sec
                sbc #1
                asl
                asl
                asl
                asl
                clc
                adc #76
                cmp IdMouseY
                bcc IdNoCard
                beq IdNoCard
                lda IdMouseY
                sec
                sbc #36
                lsr
                lsr
                lsr
                lsr
                cmp IdVisible
                bcc IdHitIndex
                lda IdVisible
                sec
                sbc #1
IdHitIndex      clc
                adc IdOffset
                tay
IdReadPileCard  sty IdIndex
                lda ($02),y
                sec
                rts

; Non-mutating counterpart of GetPileView: keep the current drawing and move
; selection scratch intact. X = pile; IdOffset is the first displayed index.
GetIdPileLayout jsr GetPileInfo
                lda PileLength
                sta IdLength
                lda #0
                sta IdOffset
                cpx PileViewPile
                bne IdLayoutDone
                lda PileViewOffset
                beq IdLayoutDone
                lda IdLength
                cmp #9
                bcc IdLayoutDone
                sec
                sbc #8
                sta IdOffset
IdLayoutDone    rts

; Full last card: six character rows. Overlapped cards: three rows, including
; the bottom border over the next card's top. Hidden strips need two rows
; for their top and bottom caps. Use full-card caps, like a left selection.
; A hidden prefix in the lower view is indicated at the first card's top cap;
; its upper half is outside the visible-card hit area, so cannot identify it.
MarkIdentifiedCard
                lda #1
                sta IdRow
                lda #3
                sta IdHeight
                ldx IdPile
                cpx #8
                bcs IdPaintRegion
                jsr GetIdPileLayout
                lda IdIndex
                sec
                sbc IdOffset
                bcc IdHiddenPrefix
                asl
                clc
                adc #4
                sta IdRow
                lda #3
                sta IdHeight
                ldy IdLength
                dey
                cpy IdIndex
                bne IdNotLast
                lda #6
                sta IdHeight
IdNotLast       lda IdOffset
                bne IdPaintRegion
                lda IdLength
                cmp #9
                bcc IdPaintRegion
                cpy IdIndex
                bne IdMaybeHidden
                lda #19
                sta IdRow
                bne IdPaintRegion
IdMaybeHidden   lda IdIndex
                cmp #7
                bcc IdPaintRegion
                lda #18
                bne IdHiddenRow
IdHiddenPrefix  lda #4
IdHiddenRow     sta IdRow
                lda #2
                sta IdHeight
IdPaintRegion   lda #0
                sta IdFrameRow
                lda IdPile
                and #7
                sta IdColumn
                asl
                asl
                clc
                adc IdColumn
                ldx IdRow
                clc
                adc ScrTabLo,x
                sta $fd
                sta $fb
                lda ColorTabHi,x
                adc #0
                sta $fe
                sec
                sbc #($d8 - >SCRMEM)
                sta $fc
                ldx IdSavedCount
IdPaintRow      ldy #0
IdPaintCell     tya
                clc
                adc $fd
                sta IdSavedLo,x
                lda $fe
                adc #0
                sta IdSavedHi,x
                lda ($fd),y
                and #15
                sta IdSavedColor,x
                lda ($fb),y
                sta IdSavedChar,x
                lda IdFrameRow
                beq IdPaintTop
                lda IdHeight
                cmp #1
                beq IdPaintBottom
                ; Leave rank/suit ink red or black; recolor only the card map.
                lda ($fb),y
                cmp #32
                bcc IdKeepInk
                cmp #44
                bcs IdKeepInk
                bcc IdPaintColor
IdPaintTop      lda FullCardMap,y
                jmp IdPaintCap
IdPaintBottom   lda FullCardMap+25,y
IdPaintCap      sta ($fb),y
IdPaintColor
                lda #ID_MARK_COLOR
                sta ($fd),y
IdKeepInk       inx
                iny
                cpy #5
                bcc IdPaintCell
                lda $fd
                clc
                adc #40
                sta $fd
                sta $fb
                bcc IdNextPaintRow
                inc $fe
                inc $fc
IdNextPaintRow  inc IdFrameRow
                dec IdHeight
                bne IdPaintRow
                stx IdSavedCount
                rts

IsRBtnPressed   !byte 0
bRBtnPress      !byte 0
RightClickX     !word 0
RightClickY     !byte 0
IdMouseY        !byte 0
IdCard          !byte 255
IdClickedPile   !byte 0
IdClickedIndex  !byte 0
IdWanted        !byte 255
IdPile          !byte 0
IdIndex         !byte 0
IdLength        !byte 0
IdOffset        !byte 0
IdVisible       !byte 0
IdRow           !byte 0
IdHeight        !byte 0
IdFrameRow      !byte 0
IdColumn        !byte 0
IdSavedCount    !byte 0
; Two fully visible cards are the maximum: 2 * 5 columns * 6 rows.
; Restore in reverse order because regions can share a top-cap row.
IdSavedLo       !fill 60,0
IdSavedHi       !fill 60,0
IdSavedColor    !fill 60,0
IdSavedChar     !fill 60,0
