!zone ConnectingGameAndGraphics
Pause           ldy #35
--              ldx #0
-               dex
                bne -
                dey
                bne --
                rts


Tirade          jsr SmallTirade
                lda retval
                bne Tirade
                rts


retval          !byte 0
SmallTirade     lda #0
                sta retval
                ldx #11
-               stx PileFrom
                stx Action
                txa
                pha
                jsr CheckPileForTirade
                lda result
                beq +
                jsr ToAcesTransfer
                lda result
                beq nopause
                pha
                jsr Pause
                pla
nopause         ora retval
                sta retval
+               pla
                tax
                dex
                bpl -
                rts


CheckPileForTirade
                ; Get card and store in Cmp
                lda #0
                sta result
                jsr GetPileInfo
                ldy PileLength
                bne +
                rts
+               dey
                lda ($02),y
                jsr GetSuitAndValue
                lda Suit
                sta SuitCmp
                lda Value
                sta ValueCmp
                ; At least a 3 (Value >= 2)
                cmp #2
                bcc success
                
                lda SuitCmp
                eor #%00000010
                tax
                lda Aces,x
                cmp #$ff
                bne +
                rts
+               jsr GetSuitAndValue
                ldx Value
                inx
                cpx ValueCmp
                bcs +
                rts
+               lda SuitCmp
                eor #%00000010
                eor #%00000001
                tax
                lda Aces,x
                cmp #$ff
                bne +
                rts
+               jsr GetSuitAndValue
                ldx Value
                inx
                cpx ValueCmp
                bcs success
                rts
success         lda #1
                sta result
                rts


; Expects pile in X
; Redraws pile
UpdatePile      cpx #8
                bcc pile_area
                txa
                sec
                sbc #8
                sta RepositoryPos
                lda #CL_DARKGREEN
                sta MapColor
                jsr DrawRepCard
                rts
pile_area       jsr PileToDB; fills xPos/yPos
                jsr DrawDB
                rts


DoUndo          ; Check if at beginning (no undo possible)
                lda ActionStackPtr
                cmp #<ActionStack
                bne +
                lda ActionStackPtr+1
                cmp #>ActionStack
                bne +
                rts
+               ; Go back with ActionStack pointer
                lda ActionStackPtr
                sec
                sbc #3
                sta ActionStackPtr
                sta $fb
                lda ActionStackPtr+1
                sbc #0
                sta ActionStackPtr+1
                sta $fc
                ; Fill Action and perform it
                ldy #0
                lda ($fb),y
                sta Action+1
                iny
                lda ($fb),y
                sta Action
                iny
                lda ($fb),y
                sta Action+2
                jsr PerformAction
                ; Redraw piles
                ldx Action
                jsr UpdatePile
                ldx Action+1
                jsr UpdatePile
                rts


DoubleClick     lda bSelected
                beq +
                rts
+               ; Find PileFrom
                lda #5
                sta modulo
                lda MouseInfo
                jsr Mod                
                lda MouseInfo+1
                cmp #4
                bcc +
                stx PileFrom
                jmp ++
+               txa
                clc
                adc #8
                sta PileFrom
                tax
                cmp #12
                bcc ++
                rts
++              ; Try Aces
                lda PileLengths,x
                bne +
                rts
+               jsr ToAcesTransfer
                lda result
                beq try_rep
                jsr Tirade
                rts
try_rep         ; If aces failed: try repository
                lda PileFrom
                cmp #8
                bcc +
                rts
+               ldx #8
rep_loop        stx PileTo
                txa
                pha
                jsr ToReposTransfer
                pla
                tax
                lda result
                beq +
                jsr Tirade
                rts
+               inx
                cpx #12
                bcc rep_loop
                rts


; Tries to transfer card to repository
; Expects: PileFrom (0-11) and PileTo filled (8-11)
ToReposTransfer lda #0
                sta result
                ; Check if transfer ok
                ldx PileTo
                stx Action+1
                jsr CanPlaceInCell
                bcc deselect; not ok
                ; Ok
                lda #1
                sta Action+2
                ldx PileFrom
                stx Action
                lda PileLengths,x
                tax
                dex
                stx PileIndexFrom;only last card in pile
                jsr RecordAction
                jsr PerformAction; sets result to 1
                lda #CL_DARKGREEN
                sta MapColor
                lda PileTo
                sec
                sbc #8
                sta RepositoryPos
                jsr DrawRepCard
                ; Deselect and/or update PileFrom
deselect        jsr DeselUpdate
                rts


DeselUpdate     lda result
                bne +
                lda bSelected
                bne +
                rts
+               lda #0
                sta bSelected
                sta PileViewOffset
                ldx PileFrom
                jsr UpdatePile
                rts


; Tries to transfer card to aces
; Expects: PileFrom filled
ToAcesTransfer  lda #0
                sta result
                ; Save last card of pile in LastCard
                ldx PileFrom
                stx Action
                jsr GetPileInfo
                ldy PileLength
                bne +
                rts
+               dey
                lda ($02),y
                sta LastCard
                ; Find PileTo and RepositoryPos
                jsr GetSuitAndValue
                lda Value
                sta ValueCmp
                lda Suit
                sta SuitCmp
                tax
                clc
                adc #4
                sta RepositoryPos
                clc
                adc #8
                sta PileTo
                sta Action+1
                ; Shared with the hover and exact foundation drop checks.
                lda LastCard
                jsr CanPlaceOnAce
                bcc desel; not ok
                ; Ok
                lda #1
                sta Action+2
                jsr RecordAction
                jsr PerformAction; sets result to 1
                lda #CL_DARKGREEN
                sta MapColor
                jsr DrawRepCard
                ; Deselect and/or update PileFrom
desel           jsr DeselUpdate
                rts


; Counts no of cards that user may transfer at once
GetTransferable ; X = target pile. Count free repository cards.
                txa
                pha
                ldy #0
                ldx #8
countloop       lda PileLengths,x
                bne prepareloop
                iny
prepareloop     inx
                cpx #12
                bne countloop
                iny
                sty Transferable; (free repcards + 1)
                ; Count empty piles (that aren't target)
                pla
                tax
                ldy #0
                lda PileLengths,x
                bne pileto_nonvoid
                ldy #255
pileto_nonvoid  ldx #7
countloop1      lda PileLengths,x
                bne prepareloop1
                iny
prepareloop1    dex
                bpl countloop1
                ; now (empty piles) is in Y
                tya
                bne has_empty_piles
                rts; returns (free rep cards + 1) in Transferable
has_empty_piles cpy #8
                bne finalize
                lda #255
                sta Transferable
                rts; returns 255 in Transferable
finalize        ; Return (free rep cards + 1) * 2^(empty piles) in Transferable
                lda Transferable
powers          asl
                bcs TransferLimit; saturate instead of wrapping at 256 cards
                dey
                bne powers
                sta Transferable
                rts
TransferLimit   lda #255
                sta Transferable
                rts


ToPileTransfer  lda #0
                sta result
                ; Find PileTo
                lda #5
                sta modulo
                lda MouseInfo
                jsr Mod
                stx PileTo
                stx Action+1
                jsr CanPlaceOnPile
                bcs PreparePileTransfer
                lda MoveTooMany
                beq DeSelect
                jsr DeSelect
                lda Transferable
                jsr ShowTMCDlg
                rts
PreparePileTransfer
                ldx PileFrom
                stx Action
                lda MoveCount
                sta Action+2; no of cards
                jsr RecordAction
                jsr PerformAction; sets result to 1
                ; Deselect and/or update piles
DeSelect        lda result
                bne +
                lda bSelected
                bne +
                rts
+               ldx PileTo
                lda #0
                sta PileViewOffset
                jsr PileToDB
                jsr DrawDB
                lda #0
                sta bSelected
                ldx PileFrom
                jsr UpdatePile
                rts


MarkRepCard     lda #0
                sta res
                ;Find PileFrom
                lda #5
                sta modulo
                ;jsr MouseToScr
                lda MouseInfo
                jsr Mod
                stx RepositoryPos
                txa
                clc
                adc #8
                sta PileFrom
                tax
                lda PileLengths,x
                bne can_mark
                rts
can_mark        inc res
                lda #0
                sta PileIndexFrom
                ldx RepositoryPos
                lda Repository,x
                sta UpperCard
                lda #CL_DARKBLUE
                sta MapColor
                jsr DrawRepCard
                rts


MarkPile        lda #0
                sta res
                ; Find marked pile
                lda #5
                sta modulo
                lda MouseInfo
                jsr Mod
                stx PileFrom
                ; Find selected pos in pile -> PileIndexFrom
                jsr GetPilePosAbstr; in SelPilePos
                lda SelPilePos
                cmp #$ff
                bne SelectVisibleCard
                ; Like Solitaire: open the lower part without selecting a card.
                ldx PileFrom
                lda PileLength
                sec
                sbc #8
                sta PileViewOffset
                stx PileViewPile
                jsr UpdatePile
                lda #0
                sta res
                rts
SelectVisibleCard
                ldx PileFrom
                jsr GetBestPilePos; in BestPilePos
                lda SelPilePos
                sta PileIndexFrom
                cmp BestPilePos
                bcs further
                lda BestPilePos
                sta PileIndexFrom
                ; Exit if PileIndex >= PileLength
further         ldx PileFrom
                jsr GetPileInfo
                lda PileLength
                bne +
                rts
+               lda PileIndexFrom
                cmp PileLength
                bcs stop_draw2; zero length
                ; Fill xPos/yPos
                ldx PileFrom
                jsr PileToDB; Draw pile to buffer first
                lda PileIndexFrom
                sta PileIndex
                jsr GetYFromPileInd
                lda res
                sta yPosDB
                ; Draw first card
                lda #CL_DARKBLUE
                sta MapColor
                ldy PileIndexFrom
                lda ($02),y
                sta UpperCard
                jsr DrawTopCardDB
                
                inc res
                
                ; Exit if PileIndex >= PileLength - 1
                ldx PileLength
                dex
                cpx PileIndexFrom
                beq stop_draw2
                ldy PileIndexFrom
                iny
                jsr DrawPileTail

stop_draw2      jsr DrawDB
                rts

;Expects pile no in X
;Writes position in pile to SelPilePos
GetPilePosAbstr jsr GetPileView
                lda DrawOffset
                bne VisiblePilePos
                lda PileLength
                cmp #9
                bcs pile_long
VisiblePilePos  lda MouseInfo+3; contains $d001
pile_normal     sec
                sbc #86                
                lsr
                lsr
                lsr
                lsr
                cmp #11
                bcc go_on
                lda #0
go_on           clc
                adc DrawOffset
                cmp PileLength
                bcs last
                sta SelPilePos
                rts
last            ldx PileLength
                dex
                stx SelPilePos
                rts
pile_long       lda MouseInfo+3
                ; Solitaire uses 189 <= sprite Y < 197. Here the pile starts
                ; 24 px lower, while the collapsed tail starts 16 px earlier.
                cmp #197
                bcc pile_normal
                cmp #205
                bcs last
                lda #$ff
                sta SelPilePos
                rts

;Expects PileIndex to be filled                
GetYFromPileInd lda PileIndex
                sec
                sbc DrawOffset
                cmp #8
                bcc oben
                lda #15
                sta res
                rts
oben            asl
                sta res
                rts

