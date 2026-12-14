!zone Game
; Records an action by pushing it onto the action stack
; Needs: Action (pileFrom, pileTo, no of cards)
RecordAction
                ; Keep undo below the dialog buffers at $c400.
                ; On exhaustion start a fresh history with this action.
                lda ActionStackPtr+1
                cmp #>(ACTION_STACK_END-2)
                bcc RecordActionReady
                bne ResetFullActionStack
                lda ActionStackPtr
                cmp #<(ACTION_STACK_END-2)
                bcc RecordActionReady
ResetFullActionStack
                lda #<ActionStack
                sta ActionStackPtr
                lda #>ActionStack
                sta ActionStackPtr+1
RecordActionReady
                lda ActionStackPtr
                sta $fb
                lda ActionStackPtr+1
                sta $fc
                ldy #0
                lda Action
                sta ($fb),y
                iny
                lda Action+1
                sta ($fb),y
                iny
                lda Action+2
                sta ($fb),y
                ; Move ActionStack pointer
                lda ActionStackPtr
                clc
                adc #3
                sta ActionStackPtr
                lda ActionStackPtr+1
                adc #0
                sta ActionStackPtr+1
                rts


;; Expects: card_lower and card_upper (0-51 each)
;DoCardsMatch    lda #0
;                sta res
;                lda card_lower
;                jsr GetSuitAndValue
;                lda Suit
;                sta SuitCmp
;                lda Value
;                sta ValueCmp
;                lda card_upper
;                jsr GetSuitAndValue
;                lda Suit
;                eor SuitCmp
;                and #%00000010
;                bne check_value
;                rts
;check_value     inc ValueCmp
;                lda ValueCmp
;                cmp Value
;                beq they_do_match
;                rts
;they_do_match   lda #1
;                sta res
;                rts
;card_lower      !byte 0
;card_upper      !byte 0


; Performs an action (card transfer)
; Needs: Action (pileFrom, pileTo, no of cards)
PerformAction   jsr ClearCardIdentify
                lda #1
                sta result
                jsr PlaceCardSound
                lda Action+1
                sta PileTo
                ldx Action; pileFrom
                stx PileFrom
                jsr GetPileInfo
                lda PileLength
                sec
                sbc Action+2; no of cards
                sta PileIndexFrom
                
                ldx PileFrom
                cpx #12
                bcc not_from_aces
                
; From an ace pile (only for undo)
                txa
                sec
                sbc #12
                tax
                lda Aces,x
                sta dummy; card in dummy
                jsr GetSuitAndValue
                lda Value
                bne +
                lda #$ff
                sta Aces,x
                jmp ++
+               dec Aces,x
                
++              ldx PileTo
                jsr GetPileInfo
                ldy PileLength
                lda dummy
                sta ($02),y
                inc PileLengths,x
                jsr Set_bWon
                rts
                
                ; Copy the stuff
not_from_aces   jsr GetPileInfo; of PileFrom
                lda $02
                clc
                adc PileIndexFrom
                sta $fb
                lda $03
                adc #0
                sta $fc
                
                ldx PileTo
                jsr GetPileInfo
                lda $02
                clc
                adc PileLength
                sta $02
                lda $03
                adc #0
                sta $03

                ldy #0
transloop       lda ($fb),y
                sta ($02),y
                iny
                cpy Action+2
                bne transloop

                ; Shorten PileFrom
                ldx PileFrom
                lda PileLengths,x
                sec
                sbc Action+2
                sta PileLengths,x
                
                ; Expand PileTo
                lda PileTo
                cmp #12
                bcc can_expand; don't expand if aces pile
                jsr Set_bWon
                rts
can_expand      lda PileLength
                clc
                adc Action+2
                ldx PileTo
                sta PileLengths,x
                jsr Set_bWon
                rts


Set_bWon        ldx #3
-               lda Aces,x
                cmp Kings,x
                bne +
                dex
                bpl -
                ; Player has won
                lda #1
                sta bWon
+               rts


;Expects pile no in X
;Writes to BestPilePos
GetBestPilePos  jsr GetPileInfo
                ldy PileLength
                cpy #1
                beq simple
                
                dey
next_try        lda ($02),y
                jsr GetSuitAndValue
                lda Suit
                sta SuitCmp
                lda Value
                sta ValueCmp
                dey
                lda ($02),y
                jsr GetSuitAndValue
                ldx ValueCmp
                inx
                cpx Value
                bne no_fit
                lda SuitCmp
                eor Suit
                and #%00000010
                beq no_fit
                tya
                beq simple
                jmp next_try
                
no_fit          iny
                sty BestPilePos
                rts
simple          lda #0
                sta BestPilePos
                rts


;Expects pile no in X
;writes addr to 0203
GetPileInfo     cpx #8
                bcc area_pile
                txa
                sec
                sbc #8
                tay
                lda #<Repository
                sta $02
                lda #>Repository
                sta $03
                jsr AddYto0203
                
                lda PileLengths,x
                bne has_card
                lda #0
                sta PileLength
                rts
has_card        lda #1
                sta PileLength
                rts
area_pile       lda #<Piles
                sta $02
                lda #>Piles
                sta $03
                lda Mult19,x
                tay
                jsr AddYto0203
                lda PileLengths,x
                sta PileLength
                rts


;Expects card no in A
GetSuitAndValue pha
                lda #13
                sta modulo
                pla
                pha
                jsr Mod
                sta Value
                stx Suit
                pla
                rts


swap_ind        !byte 0,0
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

                
DeckToPiles     lda #<Deck
                sta $fb
                lda #>Deck
                sta $fc
                ldy #51
                ldx #7
                stx PileLengths
                dex
pile0           lda ($fb),y
                sta Piles,x
                dey
                dex
                bpl pile0
                
                ldx #7
                stx PileLengths+1
                dex
pile1           lda ($fb),y
                sta Pile1,x
                dey
                dex
                bpl pile1
                
                ldx #7
                stx PileLengths+2
                dex
pile2           lda ($fb),y
                sta Pile2,x
                dey
                dex
                bpl pile2
                
                ldx #7
                stx PileLengths+3
                dex
pile3           lda ($fb),y
                sta Pile3,x
                dey
                dex
                bpl pile3
                
                ldx #6
                stx PileLengths+4
                dex
pile4           lda ($fb),y
                sta Pile4,x
                dey
                dex
                bpl pile4
                
                ldx #6
                stx PileLengths+5
                dex
pile5           lda ($fb),y
                sta Pile5,x
                dey
                dex
                bpl pile5
                
                ldx #6
                stx PileLengths+6
                dex
pile6           lda ($fb),y
                sta Pile6,x
                dey
                dex
                bpl pile6
                ldx #6
                stx PileLengths+7
                dex
pile7           lda ($fb),y
                sta Pile7,x
                dey
                dex
                bpl pile7
                rts

                
