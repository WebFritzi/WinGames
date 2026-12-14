!zone CardDrawing
DrawPiles       ldx #0
draw_pile_loop  jsr PileToDB
                jsr DrawDB
                inx
                cpx #8
                bne draw_pile_loop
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
                lda #21
                sta MapHeight
                jsr DrawScrClrMap
                pla
                tax
                rts

;Expects pile no in X
PileToDB        lda #5
                sta MapColor
                txa
                pha
                lda #0
                sta yPosDB
                sta xPosDB
                lda #4
                sta yPos
                stx dummy
                txa
                asl
                asl
                clc
                adc dummy
                sta xPos
                
                jsr GetPileView
                jsr ClearDB
                lda PileLength
                beq stop_draw
                
                ldy DrawOffset
                lda ($02),y
                jsr DrawTopCardDB
                ldy DrawOffset
                iny
                jsr DrawPileTail
stop_draw       pla
                tax
                rts

; Fill the view for pile X. A lower-part view always fits the last eight cards.
GetPileView     jsr GetPileInfo
                lda #0
                sta DrawOffset
                cpx PileViewPile
                bne NormalPileView
                lda PileViewOffset
                beq NormalPileView
                lda PileLength
                cmp #9
                bcc ClearShortView
                sec
                sbc #8
                sta DrawOffset
                sta PileViewOffset
                lda PileLength
                sta PileDrawEnd
                rts
ClearShortView  lda #0
                sta PileViewOffset
NormalPileView  lda PileLength
                cmp #9
                bcc SetPileDrawEnd
                lda #8
SetPileDrawEnd  sta PileDrawEnd
                rts

; Draw remaining visible cards starting at Y, preserving the current MapColor.
DrawPileTail    cpy PileDrawEnd
                bcs DrawCollapsedLast
                lda ($02),y
                inc yPosDB
                inc yPosDB
                jsr DrawCoverCardDB
                iny
                jmp DrawPileTail
DrawCollapsedLast
                lda DrawOffset
                bne PileTailDone
                lda PileLength
                cmp #9
                bcc PileTailDone
                lda #15
                sta yPosDB
                ldy PileLength
                dey
                lda ($02),y
                jsr DrawCoverCardDB
PileTailDone    rts

;Expects pos in yPosDB, card no in A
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

;Expects pos in yPosDB, card no in A
DrawCoverCardDB tax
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
                pla
                tay
                rts

;Draws card content to double buffer with Value and Suit to yPosDB
DrawSuitValDB   lda yPosDB
                pha
               
                lda Suit
                and #%00000010
                sta clr

                inc yPosDB
                lda #1
                sta xPosDB
                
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
                
; Draws a repository or aces card
; Expects RepositoryPos (0-7) and MapColor
DrawRepCard     ldx #1
                stx yPos
                lda RepositoryPos
                asl
                asl
                clc
                adc RepositoryPos
                tax
                stx xPos
                ;Draw empty rep card
                lda #<RepCardMap
                sta $fb
                lda #>RepCardMap
                sta $fc
                lda #5
                sta MapWidth
                lda #3
                sta MapHeight
                ldx yPos
                ldy xPos
                jsr PosToScrMem
                jsr DrawMapFixedClr
                
                inc xPos
                inc yPos
                lda RepositoryPos
                clc
                adc #8
                tax
                jsr GetPileInfo
                lda PileLength
                bne is_card
                cpx #12
                bcs is_aces_pile
                ; draw empty rep pile
                lda #CL_DARKBLUE
                sta clr
                lda #0
                jsr DrawCharColor
                lda #0
                inc xPos
                jsr DrawCharColor
                lda #0
                inc xPos
                jsr DrawCharColor
                rts
is_aces_pile    txa
                sec
                sbc #12
                tax
                and #%00000010
                sta clr
                lda Aces,x
                cmp #$ff
                bne is_card
                inc xPos
                lda SuitToChar,x
                jsr DrawCharColor
                rts
is_card         ldy #0
                lda ($02),y
                jsr GetSuitAndValue
                lda Suit
                and #%00000010
                sta clr
                ldx Value
                cpx #9
                beq its_a_rep_ten
                
                lda ValueToChar,x
                jsr DrawCharColor
                inc xPos
                lda #32
                jsr DrawCharColor
                inc xPos
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColor
                rts
its_a_rep_ten   lda #49
                jsr DrawCharColor
                inc xPos
                lda #58
                jsr DrawCharColor
                inc xPos
                ldx Suit
                lda SuitToChar,x
                jsr DrawCharColor
                rts

