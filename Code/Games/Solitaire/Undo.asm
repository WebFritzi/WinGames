!zone Undo
; A three-byte record describes the inverse of one action:
; transfer: (target << 4 | source), card count, previous foundation card
; stock:    8, previous face-down count, unused
; flip:     9 + tableau index, unused, unused
; Preserve A/X/Y; carry set refuses a new action if RAM is exhausted.
SaveUndo        pha
                txa
                pha
                tya
                pha
                lda PileTo
                asl
                asl
                asl
                asl
                ora PileFrom
                sta UndoAction
                ldx PileFrom
                lda PileLengths,x
                sec
                sbc PileIndexFrom
                sta UndoAction+1
                lda #0
                sta UndoAction+2
                ldx PileTo
                cpx #8
                bcc RecordUndo
                txa
                sec
                sbc #8
                tax
                lda Aces,x
                sta UndoAction+2
                jmp RecordUndo

SaveStockUndo   pha
                txa
                pha
                tya
                pha
                lda #8
                sta UndoAction
                lda PileVisibleInds+7
                sta UndoAction+1
                lda #0
                sta UndoAction+2
                jmp RecordUndo

SaveFlipUndo    pha
                txa
                pha
                tya
                pha
                txa
                clc
                adc #9
                sta UndoAction
                lda #0
                sta UndoAction+1
                sta UndoAction+2

RecordUndo      lda UndoStackPtr
                clc
                adc #3
                sta UndoNextPtr
                lda UndoStackPtr+1
                adc #0
                sta UndoNextPtr+1
                cmp #>UNDO_STACK_END
                bcc record_fits
                bne history_full
                lda UndoNextPtr
                bne history_full
record_fits     lda UndoStackPtr
                sta $fb
                lda UndoStackPtr+1
                sta $fc
                ldy #0
record_bytes    lda UndoAction,y
                sta ($fb),y
                iny
                cpy #3
                bcc record_bytes
                lda UndoNextPtr
                sta UndoStackPtr
                lda UndoNextPtr+1
                sta UndoStackPtr+1
                lda #1
                sta UndoValid
                clc
record_return   pla
                tay
                pla
                tax
                pla
                rts
history_full    lda #1
                sta UndoFull
                sec
                bcs record_return

Undo            lda UndoValid
                bne pop_action
                rts
pop_action      lda UndoStackPtr
                sec
                sbc #3
                sta UndoStackPtr
                sta $fb
                lda UndoStackPtr+1
                sbc #0
                sta UndoStackPtr+1
                sta $fc
                ldy #0
read_action     lda ($fb),y
                sta UndoAction,y
                iny
                cpy #3
                bcc read_action
                lda UndoAction
                and #15
                cmp #8
                bcc undo_transfer
                beq undo_stock
                sec
                sbc #9
                tax
                inc PileVisibleInds,x
                jmp undo_redraw

undo_transfer   sta PileTo
                lda UndoAction
                lsr
                lsr
                lsr
                lsr
                sta PileFrom
                tax
                cpx #8
                bcc from_tableau
                txa
                sec
                sbc #8
                tax
                lda Aces,x
                sta DummyPile
                lda UndoAction+2
                sta Aces,x
                jmp append_cards
from_tableau    jsr GetPileInfo
                lda PileLength
                sec
                sbc UndoAction+1
                sta PileLengths,x
                tay
                ldx #0
copy_back       lda ($02),y
                sta DummyPile,x
                iny
                inx
                cpx UndoAction+1
                bcc copy_back
append_cards    ldx PileTo
                jsr GetPileInfo
                ldy PileLength
                ldx #0
append_back     lda DummyPile,x
                sta ($02),y
                iny
                inx
                cpx UndoAction+1
                bcc append_back
                ldx PileTo
                tya
                sta PileLengths,x
                jmp undo_redraw

undo_stock      lda UndoAction+1
                beq undo_recycle
                cmp PileLengths+7
                beq restore_stock_count
                ; Drawing rotated the card at oldVisible-1 to the end.
                sec
                sbc #1
                sta UndoStockIndex
                ldx PileLengths+7
                dex
                lda Pile7,x
                sta UndoAction+2
                dex
shift_stock     lda Pile7,x
                sta Pile7+1,x
                cpx UndoStockIndex
                beq stock_shifted
                dex
                bpl shift_stock
stock_shifted   ldx UndoStockIndex
                lda UndoAction+2
                sta Pile7,x
restore_stock_count
                lda UndoAction+1
                sta PileVisibleInds+7
                jmp undo_redraw
undo_recycle    ldx PileLengths+7
                dex
                ldy #0
reverse_stock   lda Pile7,x
                sta DummyPile,y
                iny
                dex
                bpl reverse_stock
                ldx PileLengths+7
                dex
restore_stock   lda DummyPile,x
                sta Pile7,x
                dex
                bpl restore_stock
                lda #0
                sta PileVisibleInds+7

undo_redraw     lda #0
                sta UndoFull
                sta LastAction+2
                sta bSelected
                sta Offset
                sta bButtonPressing
                sta bMouseInButton
                sta UndoValid
                lda UndoStackPtr
                cmp #<UNDO_STACK
                bne more_actions
                lda UndoStackPtr+1
                cmp #>UNDO_STACK
                beq history_empty
more_actions    inc UndoValid
history_empty   jsr MayFillEmAll
                jsr DrawPiles
                jmp DrawPanel

ResetUndo       lda #<UNDO_STACK
                sta UndoStackPtr
                lda #>UNDO_STACK
                sta UndoStackPtr+1
                lda #0
                sta UndoValid
                sta UndoFull
                rts

; Never overwrite older history or continue unrecorded on memory exhaustion.
; Defer the message until the action's caller has finished redrawing.
CheckUndoFull   lda UndoFull
                bne show_history_full
                rts
show_history_full
                lda #0
                sta UndoFull
                jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_ABOUT
                sta DialogMode
                lda #<UndoErrorMap
                sta $fb
                lda #>UndoErrorMap
                sta $fc
                lda #20
                sta MapWidth
                lda #11
                sta MapHeight
                ldy #10
                ldx #6
                jsr PosToScrMem
                jmp DrawMap
