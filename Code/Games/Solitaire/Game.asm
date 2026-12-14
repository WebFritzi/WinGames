!zone Game
; Expects card index in Y and pile index in X
MoveCardToEnd   lda Pile7,y
                sta dummy
                tya
                tax
                inx
-               lda Pile7,x
                sta Pile7,y
                inx
                iny
                cpx PileLength
                bcc -
                ldx PileLength
                dex
                lda dummy
                sta Pile7,x
                rts


FillEmAll       ldx #6
                lda #0
-               sta PileLengths,x
                sta PileVisibleInds,x
                dex
                bpl -
                lda #12
                sta Aces
                lda #25
                sta Aces+1
                lda #38
                sta Aces+2
                lda #51
                sta Aces+3
                rts
                
                
; Fills bMayFillEmAll
MayFillEmAll    lda #0
                sta bMayFillEmAll
                ldx #6
-               lda PileVisibleInds,x
                bne +
                dex
                bpl -
                ldx #7
                lda PileLengths,x
                bne +
                lda #1
                sta bMayFillEmAll
+               rts


DeckToPiles     lda #<Deck
                sta $fb
                lda #>Deck
                sta $fc
                ldy #51
                
                ldx #1
                stx PileLengths+0
                dex
                stx PileVisibleInds+0
                lda ($fb),y
                sta Piles,x
                dey
                
                ldx #2
                stx PileLengths+1
                dex
                stx PileVisibleInds+1
pile1           lda ($fb),y
                sta Pile1,x
                dey
                dex
                bpl pile1
                
                ldx #3
                stx PileLengths+2
                dex
                stx PileVisibleInds+2
pile2           lda ($fb),y
                sta Pile2,x
                dey
                dex
                bpl pile2
                
                ldx #4
                stx PileLengths+3
                dex
                stx PileVisibleInds+3
pile3           lda ($fb),y
                sta Pile3,x
                dey
                dex
                bpl pile3
                
                ldx #5
                stx PileLengths+4
                dex
                stx PileVisibleInds+4
pile4           lda ($fb),y
                sta Pile4,x
                dey
                dex
                bpl pile4
                
                ldx #6
                stx PileLengths+5
                dex
                stx PileVisibleInds+5
pile5           lda ($fb),y
                sta Pile5,x
                dey
                dex
                bpl pile5
                
                ldx #7
                stx PileLengths+6
                dex
                stx PileVisibleInds+6
pile6           lda ($fb),y
                sta Pile6,x
                dey
                dex
                bpl pile6
                
                ; pile on the right
                ldx #24
                stx PileLengths+7
                stx PileVisibleInds+7
                dex
pile7           lda ($fb),y
                sta Pile7,x
                dey
                dex
                bpl pile7
                rts


;Transfers cards internally.
;Needs PileFrom, PileIndexFrom, and PileTo filled
TransferCards   jsr SaveUndo
                bcc transfer_recorded
                rts
transfer_recorded
                jsr PlaceCardSound
                ldx PileFrom
                stx LastAction
                jsr GetPileInfo
                
                ; Copy to dummy pile
                ldy PileIndexFrom
                ldx #0
transloop1      lda ($02),y
                sta DummyPile,x
                inx
                iny
                cpy PileLength
                bne transloop1
                ; Save no of cards for transfer
                stx LastAction+2
                ; Shorten pilefrom by X cards
                ldx PileFrom
                lda PileLengths,x
                sec
                sbc LastAction+2
                sta PileLengths,x
                
                ; Transfer to target pile
                ldx PileTo
                stx LastAction+1
                jsr GetPileInfo
                ldx #0
                ldy PileLength
transloop2      lda DummyPile,x
                sta ($02),y
                iny
                inx
                cpx LastAction+2
                bne transloop2
                
                ; Remember the target's previous length.
                lda PileLength
                sta LastAction+3
                
                ; Expand pileTo->Length by LastAction+2 cards
                lda PileTo
                cmp #8
                bcc can_expand; don't expand if aces pile
                rts
can_expand      lda PileLength
                clc
                adc LastAction+2
                ldx PileTo
                sta PileLengths,x
                rts

                
;Expects pile no in X
;writes addr to 0203
;changes: A,Y
GetPileInfo     cpx #8
                bcc noaces_pile
                lda #0
                sta PileLength
                sta PileVisibleInd
                txa
                sec
                sbc #8
                tay
                lda #<Aces
                sta $02
                lda #>Aces
                sta $03
                jsr AddYto0203
                rts
noaces_pile     lda #<Piles
                sta $02
                lda #>Piles
                sta $03
                lda Mult19,x
                tay
                jsr AddYto0203
                lda PileLengths,x
                sta PileLength
                lda PileVisibleInds,x
                sta PileVisibleInd
                rts
                
;Expects card no in A
GetSuitAndValue ; If Aces,x still equals $ff
                cmp #$ff
                bne +
                sta Value
                ; Suit not important
                rts
+               pha
                lda #13
                sta modulo
                pla
                pha
                jsr Mod
                sta Value
                stx Suit
                pla
                rts

; Shuffles the deck
ShuffleDeck     lda #52
                sta modulo
                ldy #0
once_more       jsr Random
                jsr Mod
                sta swap_ind
                jsr Random
                jsr Mod
                sta swap_ind+1
                tax
                lda Deck,x
                sta $fb
                ldx swap_ind
                lda Deck,x
                ldx swap_ind+1
                sta Deck,x
                lda $fb
                ldx swap_ind
                sta Deck,x
                dey
                bne once_more
                rts
swap_ind        !byte 0,0

