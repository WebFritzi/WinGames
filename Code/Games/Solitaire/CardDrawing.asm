!zone CardDrawing
DrawPiles       ldx #0
                stx Offset
draw_pile_loop  jsr DrawPile
                inx
                cpx #7
                bcc draw_pile_loop
                rts
                
;Expects pile no in X and Offset filled
DrawPile        jsr PileToDB
                jsr DrawDB
                rts
                
DrawPanel       jsr PanelToDB
                jsr DrawDB
                rts


PanelToDB       jsr ClearDB
                lda #<AcesMap
                sta $fb
                lda #>AcesMap
                sta $fc
                lda #9
                sta MapHeight
                lda #35
                lda #0
                sta yPosDB
                jsr DrawMapToDB
                
                ; Draw UD pile
                ; One, two or more on UD pile
                ldx #7
                ldy PileVisibleInds,x
                sty UD_HasCards
                beq free_place
                ; has cards
                dey
                cpy #2
                bcc +
                ldy #2
+               lda OneTwoThreeLo,y
                sta $fb
                lda OneTwoThreeHi,y
                sta $fc
                lda #1
                sta MapHeight
                lda #11
                sta yPosDB
                jsr DrawMapToDB
                lda VIC+21
                and #%11110011
                sta VIC+21
                jsr DrawUDPile
                jmp fill_aces
                
free_place      lda VIC+16
                ora #%11001100
                sta VIC+16
                jsr MayFillEmAll
                lda bMayFillEmAll
                bne +
                lda VIC+21
                and #%00111111
                ora #%00001100
                sta VIC+21
                jmp fill_aces
                ; bMayFillEmAll = true
+               jsr DrawButtonChars
                lda VIC+21
                and #%11110011
                ora #%11000000
                sta VIC+21
                
fill_aces       lda #9
                sta yPosDB
                ; Start a loop
                lda #4
                sta counter
-               dec counter
                bmi draw_stack
                dec yPosDB
                dec yPosDB
                ldx counter
                lda Aces,x
                bmi -
                ; draw suit and value
                jsr GetSuitAndValue
                lda #1
                sta xPosDB
                lda Suit
                and #%11111110
                sta clr
                ldx Value
                cpx #9
                beq its_a_rep_ten
                ; Not a ten
                ldx Value
                lda ValueToChar,x
                jsr DrawCharColorDB
                inc xPosDB
                lda #32
                jsr DrawCharColorDB
                inc xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                jmp -
its_a_rep_ten   ; A ten
                lda #49
                jsr DrawCharColorDB
                inc xPosDB
                lda #58
                jsr DrawCharColorDB
                inc xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                jmp -
                
draw_stack      ; Draw stack (waste)
                ;lda Stats_DrawOne
                ;beq three_cards
                ; one card to pull
                lda #12
                sta yPosDB
                lda #0
                sta is_ud
                ldx #7
                jsr GetPileInfo
                ldy PileLength
                tya
                sec
                sbc PileVisibleInd
                sta cards_on_stack
                beq draw_panel; nothing to paint
                dey
                lda ($02),y; Show 'last card' of stack
                jsr DrawTopCardDB
                ; One, two or more on stack
                lda PileLength
                sec
                sbc PileVisibleInd
                tay; length in y
                dey
                cpy #2
                bcc +
                ldy #2
+               lda OneTwoThreeLo,y
                sta $fb
                lda OneTwoThreeHi,y
                sta $fc
                lda #1
                sta MapHeight
                lda #17
                sta yPosDB
                jsr DrawMapToDB
                
;                jmp draw_panel
;three_cards     ; three cards to pull
;                lda #12
;                sta yPosDB
;                lda #0
;                sta is_ud
;                ldx #7
;                jsr GetPileInfo
;                ldy PileVisibleInd
;                cpy PileLength
;                bcs draw_panel; nothing to paint
;                ldy PileLength
;                dey
;                lda ($02),y; Show 'last card' of stack
;                jsr DrawTopCardDB
                
draw_panel      ; Perpare draw buffer
                lda #35
                sta xPos
                lda #1
                sta yPos
                rts
cards_on_stack  !byte 0


DrawButtonChars lda #<ButtonMap
                sta $fb
                lda #>ButtonMap
                sta $fc
                lda #5
                sta MapWidth
                lda #3
                sta MapHeight
                lda #9
                sta yPosDB
                jsr DrawMapToDB
                rts


DrawUDPile      lda #<UDMap
                sta $fb
                lda #>UDMap
                sta $fc
                lda #2
                sta MapHeight
                lda #9
                sta yPosDB
                jsr DrawMapToDB
                ; Correct pattern
                inc yPosDB
                lda #1
                sta xPosDB
                lda Stats_CardColor
                sta clr
                lda Stats_Pattern
                asl
                clc
                adc #166
                sta char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
                rts


;Draws double buffer to xPos/yPos
DrawDB          tax
                pha
                lda #<DBScrMap
                sta $fb
                lda #>DBScrMap
                sta $fc
                lda #<DBColMap
                sta $02
                lda #>DBColMap
                sta $03
                ldx yPos
                ldy xPos
                jsr PosToScrMem
                lda #5
                sta MapWidth
                lda #24
                sta MapHeight
                jsr DrawScrClrMap
                pla
                tax
                rts


;Expects pile no in X and Offset filled
PileToDB        cpx #7
                bcc +
                jmp PanelToDB
                ; save X on stack
+               txa
                pha
                ; Initialize MapColor and x/yPosDB
                lda #CL_DARKGREEN
                sta MapColor
                lda #0
                sta yPosDB
                sta xPosDB
                ; Fill x/yPos (where will DB be painted on screen)
                lda #1
                sta yPos
                stx dummy
                txa
                asl
                asl
                clc
                adc dummy
                sta xPos
                ; Fill DB with green
                jsr GetPileInfo
                jsr ClearDB
                ; Compute no of cards to draw
                lda PileLength
                sec
                sbc Offset
                beq stop_draw
                ; Draw first card to DB
                ; Offset < VisibleInd <=> ud=true
                lda #0
                sta is_ud
                ldy Offset
                cpy PileVisibleInd
                bcs +
                lda #1
                sta is_ud
+               lda ($02),y
                jsr DrawTopCardDB
                ; Compute no of cards to draw
                lda PileLength
                sec
                sbc Offset
                cmp #1; If only 1=>stop
                beq stop_draw
                ; Distinguish long/short pile to draw(!)
                cmp #11; If less than 11=>short pile
                bcc short_pile
                
                ; It's a long pile
                ldy Offset
                iny
draw_down1      cpy PileVisibleInd
                php
                pla
                and #%00000001
                eor #%00000001
                sta is_ud
                lda ($02),y
                inc yPosDB
                inc yPosDB
                jsr DrawCoverCardDB
                iny
                cpy #9
                bne draw_down1
                
                inc yPosDB
                ldy PileLength
                dey
                lda ($02),y
                jsr DrawCoverCardDB
                pla
                tax
                rts
                
short_pile      ldy Offset
                iny
draw_down       cpy PileVisibleInd
                php
                pla
                and #%00000001
                eor #%00000001
                sta is_ud
                lda ($02),y
                inc yPosDB
                inc yPosDB
                jsr DrawCoverCardDB
                iny
                cpy PileLength
                bne draw_down
                
stop_draw       pla
                tax
                rts


is_ud           !byte 0; upside-down or not
;Expects pos in yPosDB, card no in A, MapColor, and is_ud (upside-down)
DrawTopCardDB   jsr GetSuitAndValue
                lda #<FullCardMap
                sta $fb
                lda #>FullCardMap
                sta $fc
                lda yPosDB
                sta dummy
                asl
                asl
                clc
                adc dummy
                adc #29
                tax
                ldy #29
drawtoploop     lda ($fb),y
                sta DBScrMap,x
                lda MapColor
                sta DBColMap,x
                dex
                dey
                bpl drawtoploop
                jsr DrawSuitValDB
                rts


covers_ud       !byte 0; internal variable
;Expects pos in yPosDB, card no in A, MapColor
DrawCoverCardDB pha
                ; Find out if card covers an ud card
                dey
                cpy PileVisibleInd
                php
                pla
                and #%00000001
                eor #%00000001
                sta covers_ud
                iny
                
                pla
                tax
                tya
                pha
                txa
                jsr GetSuitAndValue
                lda #<CoverCardMap
                sta $fb
                lda #>CoverCardMap
                sta $fc
                
                lda yPosDB
                sta dummy
                asl
                asl
                clc
                adc dummy
                adc #29
                tax
                ldy #29
drawcovloop     lda ($fb),y
                sta DBScrMap,x
                lda MapColor
                sta DBColMap,x
                dex
                dey
                bpl drawcovloop
                
                jsr DrawSuitValDB
                
                ; correct this if card covers upside-down card
                lda covers_ud
                beq covers_normal
                lda #1
                sta xPosDB
                lda Stats_CardColor
                sta clr
                ; Set char for pattern
                lda Stats_Pattern
                asl
                clc
                adc #167
                sta char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
covers_normal   pla
                tay
                rts

cntr            !byte 0
char_ptrn       !byte 0
;Draws card content to double buffer with Value and Suit at yPosDB
DrawSuitValDB   lda yPosDB
                pha
                inc yPosDB
                lda #1
                sta xPosDB
                
                lda is_ud
                beq not_ud
                ; Draw upside-down card
                lda Stats_CardColor
                sta clr
                lda #3
                sta cntr
                ; Set char for pattern
                lda Stats_Pattern
                asl
                clc
                adc #166
                sta char_ptrn
wieeda          lda char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
                inc xPosDB
                lda char_ptrn
                jsr DrawCharColorDB
                lda #1
                sta xPosDB
                inc yPosDB
                dec cntr
                bpl wieeda
                
                pla
                sta yPosDB               
                rts
                
not_ud          lda Suit
                and #%00000010
                sta clr
                ldx Value
                cpx #9
                beq its_a_ten
                
                lda ValueToChar,x
                jsr DrawCharColorDB
                inc xPosDB
                inc xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                inc yPosDB
                inc yPosDB
                inc yPosDB
                ldx Value
                lda ValueToChar,x
                jsr DrawCharColorDB
                dec xPosDB
                dec xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                
                pla
                sta yPosDB               
                rts
                
its_a_ten       lda #49
                jsr DrawCharColorDB
                inc xPosDB
                lda #58
                jsr DrawCharColorDB
                inc xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                inc yPosDB
                inc yPosDB
                inc yPosDB
                lda #58
                jsr DrawCharColorDB
                dec xPosDB
                lda #49
                jsr DrawCharColorDB
                dec xPosDB
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColorDB
                
                pla
                sta yPosDB
                rts

