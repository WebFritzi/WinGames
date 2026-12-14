!zone ConnectingGameAndGraphics
PressButton     lda #CL_LIGHTGREY
                sta col7
                lda #CL_DARKGREY
                sta col6
                lda #<ButtonPrMap
                sta $fb
                lda #>ButtonPrMap
                sta $fc
                lda #5
                sta MapWidth
                lda #3
                sta MapHeight
                ldy #35
                ldx #10
                jsr PosToScrMem
                jsr DrawMap
                rts


ReleaseButton   lda #CL_LIGHTGREY
                sta col6
                lda #CL_DARKGREY
                sta col7
                lda #<ButtonMap
                sta $fb
                lda #>ButtonMap
                sta $fc
                lda #5
                sta MapWidth
                lda #3
                sta MapHeight
                ldy #35
                ldx #10
                jsr PosToScrMem
                jsr DrawMap
                rts
                

IsInButton      lda #0
                sta res
                lda VIC+16
                and #%00000001
                beq +
                lda VIC
                cmp #52
                bcc +
                cmp #84
                bcs +
                lda VIC+1
                cmp #134
                bcc +
                cmp #150
                bcs +
                inc res
+               rts


DoubleClick     lda bSelected
                beq +
                rts
+               lda Rect
                cmp #35
                bcs in_panel
                ; here: if dbl clicked in piles
                ; Find PileFrom
                lda #5
                sta modulo
                lda Rect
                jsr Mod
                stx PileFrom
                ; Check if aces transfer is ok
                jsr GetPileInfo
                ldy PileLength
                cpy PileVisibleInd
                bne check_aces_tr
                rts
check_aces_tr   dey
                sty PileIndexFrom
                lda ($02),y
                jsr GetSuitAndValue
                lda Value
                sta ValueCmp
                ldx Suit
                lda Aces,x
                jsr GetSuitAndValue
                ldx Value
                inx
                cpx ValueCmp
                beq yesgoaces
                rts
yesgoaces       lda Suit
                clc
                adc #8
                sta PileTo
                jsr TransferCards
                ; Update piles visually
                ldx PileFrom
                lda #0
                sta Offset
                jsr DrawPile
                jsr DrawPanel
                jsr CheckWon
                rts
in_panel        ; Dblclicked in panel
                lda Rect+2
                cmp #155
                bcs +
                rts
+               ldx #7
                stx PileFrom
                jsr GetPileInfo
                ldy PileLength
                cpy PileVisibleInd
                ; if there is a card
                bne check_aces_tr
                rts
                

Deselect        lda #0
                sta bSelected
                sta Offset
                ldx PileFrom
                jsr DrawPile
                rts


ClickedPanel    lda Rect+1
                cmp #10
                bcc +
                cmp #13
                bcs +
                jsr MouseToScr
                lda Rect
                cmp #35
                bcs +
                rts
+               lda bMayFillEmAll
                beq +
                jsr IsInButton
                lda res
                beq +
                jsr ReleaseButton
                rts
+               lda Rect+2
                cmp #127
                bcc clicked_aces
                cmp #135
                bcc nothing
                cmp #155
                bcc clicked_udpile
                ; Clicked stack
                jsr ClickedStack
nothing         rts
clicked_udpile  jsr ClickedUDPile
                rts
clicked_aces    lda bSelected
                beq nothing
                jsr IsPointerInFoundationWidth
                bcs drop_on_aces
                jmp Deselect
drop_on_aces
                jsr ToAcesTransfer
                rts


ClickedStack    ldx #7
                jsr GetPileInfo
                lda PileLength
                cmp PileVisibleInd
                bne +
                rts
+               lda bSelected
                beq +
                jsr Deselect
                rts
+               jsr MarkPile7
                lda #1
                sta bSelected
                rts


ClickedUDPile   lda bSelected
                beq +
                jsr Deselect
                rts
                ; not selected
+               ldx #7
                lda PileLengths,x
                bne +
                rts
                ; complete pile isn't empty
+               jsr SaveStockUndo
                bcc stock_recorded
                rts
stock_recorded
                jsr PlaceCardSound
                ldx #7
                jsr GetPileInfo
                ldy PileVisibleInd
                beq stack_to_ud
                ;
                dec PileVisibleInds,x
                cpy PileLength
                beq +
                dey
                jsr MoveCardToEnd
                ;
+               jsr DrawPanel
                rts

stack_to_ud     ; all cards are on stack -> turn it upside down
                lda PileLength
                beq letitbe
                ldx #7
                sta PileVisibleInds,x
                tax
                dex
                ldy #0
-               lda Pile7,x
                sta DummyPile,y
                iny
                dex
                bpl -
                ldx PileLength
                dex
-               lda DummyPile,x
                sta Pile7,x
                dex
                bpl -
                jsr DrawPanel
letitbe         rts
                
MarkPile7       jsr PanelToDB; fills xPos/yPos for DrawDB
                ;lda Stats_DrawOne
                ;beq itsthree
                ; one card to select
                lda #12
                sta yPosDB
                lda #CL_DARKBLUE
                sta MapColor
                lda #0
                sta is_ud
                ldx #7
                ldy PileLengths,x
                dey
                stx PileFrom
                sty PileIndexFrom
                lda ($02),y
                sta UpperCard
                jsr DrawTopCardDB
                jsr DrawDB
                lda #CL_DARKGREEN
                sta MapColor
                rts
;itsthree        ; three cards to select
;                rts
                
                
ClickedPiles    lda bSelected
                bne selected
                jsr NoSelClick
                lda res; if 0 then no selection
                sta bSelected
                rts
selected        jsr GetTableauPointerTarget
                bcs drop_on_pile
                jmp Deselect
drop_on_pile    jsr ToPileTransfer
                rts


NoSelClick      lda #0
                sta res
                ; Find pile
                lda #5
                sta modulo
                lda Rect
                jsr Mod
                ; now pile_from is in X
                cpx #7
                bcc +
                rts
+               lda Offset
                beq offset_is_zero
                cpx PileFrom
                beq offset_is_zero
                jsr Deselect
                rts
offset_is_zero  stx PileFrom
                jsr GetPileInfo
                ; Decide select/open last card
                lda PileLength
                beq +
                cmp PileVisibleInd
                bne WannaSelect
                ; Open last card
                jsr SaveFlipUndo
                bcc flip_recorded
                rts
flip_recorded
                dec PileVisibleInds,x
                lda #0
                sta Offset
                jsr DrawPile
                jsr PlaceCardSound
                jsr MayFillEmAll
                lda bMayFillEmAll
                beq +
                jsr DrawPanel; draws the button instead of free place
+               rts

WannaSelect     ; Find selected pos in pile => PileIndexFrom
                jsr GetPileIndAbstr; fills SelPileInd
                lda SelPileInd
                cmp #$ff
                bne +
                ; Draw lower part of pile ;;;;;;;;;;;;;;;;;;;;
                ; MAYBE: - SaveScreen
                ;        - GreyOutEverythingElse
                lda #8
                sta Offset
                jsr DrawPile
                rts
                ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
+               ldx PileFrom; has been filled in NoSelClick
                lda SelPileInd
                sta PileIndexFrom
                cmp PileVisibleInd
                bcs +
                lda PileVisibleInd
                sta PileIndexFrom
                
                ; Exit if PileIndexFrom >= PileLength (actually never happens)
+               ldx PileFrom
                jsr GetPileInfo;     necessary????????????????????????????
                lda PileIndexFrom
                cmp PileLength
                ;bcs stop_draw2; zero selection length
                bcc +
                jmp stop_draw
+               ; Fill yPosDB
                ldx PileFrom
                jsr PileToDB; Draw pile to buffer first
                lda PileIndexFrom
                sta pile_index
                jsr GetYFromPileInd
                lda res
                sta yPosDB
                ; Draw first card
                lda #CL_DARKBLUE
                sta MapColor
                lda #0
                sta is_ud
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
                ; Distinguish between short and long piles
                txa
                sec
                sbc Offset
                cmp #10
                bcc normal_pail
;it's a long pile
                ldy PileIndexFrom
                iny
draw_down2      lda ($02),y
                inc yPosDB
                inc yPosDB
                jsr DrawCoverCardDB
                iny
                cpy #9
                bne draw_down2
                
                inc yPosDB
                ldy PileLength
                dey
                lda ($02),y
                jsr DrawCoverCardDB
                jsr DrawDB
                lda #CL_DARKGREEN
                sta MapColor
                rts
                ;it's a short pile
normal_pail     ldy PileIndexFrom
                iny
draw_down3      lda ($02),y
                inc yPosDB
                inc yPosDB
                jsr DrawCoverCardDB
                iny
                cpy PileLength
                bne draw_down3
                
stop_draw2      jsr DrawDB; xPos/yPos have been filled in NoSelClick
                lda #CL_DARKGREEN
                sta MapColor
                rts

                
pilelen         !byte 0; internal
;Expects pile no in X
;Writes to SelPilePos
GetPileIndAbstr lda PileLength
                sec
                sbc Offset
                sta pilelen
                cmp #11
                bcs pile_long
                lda Rect+2; contains $d001
pile_normal     sec
                sbc #62
                lsr
                lsr
                lsr
                lsr
                cmp #14
                bcc go_on
                lda #0
go_on           cmp pilelen
                bcs last
                clc
                adc Offset
                sta SelPileInd
                rts
last            ldx PileLength
                dex
                stx SelPileInd
                rts
pile_long       lda Rect+2
                cmp #189
                bcc pile_normal
                cmp #197
                bcs last
                lda #$ff
                sta SelPileInd
                rts


pile_index      !byte 0
;Expects pile_index to be filled, result in res
GetYFromPileInd lda PileLength
                sec
                sbc Offset
                sta pilelen
                cmp #11
                bcs pile_long1
                lda pile_index
                sec
                sbc Offset
doch_normal     asl
                sta res
                rts
pile_long1      lda pile_index
                cmp #8
                bcc doch_normal
                lda #17
                sta res
                rts


ToAcesTransfer  ; Get suit and value from card
                ldx PileFrom
                jsr GetPileInfo
                ldy PileLength
                dey
                lda ($02),y
                sta MoveCandidate
                ; Get ace suit
                lda Rect+2
                sec
                sbc #62
                lsr
                lsr
                lsr
                lsr
                tax
                lda MoveCandidate
                jsr CanPlaceOnAce
                bcc desel
                txa
                clc
                adc #8
                sta PileTo
                ; Ok
                ldx PileFrom
                lda PileLengths,x
                tax
                dex
                stx PileIndexFrom;only last card in pile
                jsr TransferCards
                jsr DrawPanel
desel           jsr Deselect
                jsr CheckWon
                rts
                

CheckWon        lda Aces
                cmp #12
                bne +
                lda Aces+1
                cmp #25
                bne +
                lda Aces+2
                cmp #38
                bne +
                lda Aces+3
                cmp #51
                bne +
                lda #1
                sta bWon
+               rts

                
IsKing          lda #0
                sta res
                lda #13
                sta modulo
                lda UpperCard
                jsr Mod
                cmp #12
                bne +
                lda #1
                sta res
+               rts
                

ToPileTransfer  ; Find PileTo
                lda #5
                sta modulo
                lda Rect
                jsr Mod
                stx PileTo
                jsr CanPlaceOnPile
                bcs go_transfer
                jmp DeSelect
go_transfer     jsr TransferCards
                ldx PileTo
                lda #0
                sta Offset
                jsr DrawPile
                ; Deselect
DeSelect        jsr Deselect
                rts

