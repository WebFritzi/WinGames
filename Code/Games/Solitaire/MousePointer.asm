!zone MousePointer
; Both clicks and hover feedback use these validators. Carry means legal;
; neither changes cards, selection indices, the selected head or undo history.
; X = tableau target, UpperCard = first card of the selected sequence.
CanPlaceOnPile  cpx #7
                bcs move_rejected
                cpx PileFrom
                beq move_rejected
                jsr GetPileInfo
                ldy PileLength
                bne check_pile_top
                jsr IsKing
                lda res
                bne move_allowed
                clc
                rts
check_pile_top  cpy PileVisibleInd
                beq move_rejected
                dey
                lda ($02),y
                jsr GetSuitAndValue
                lda Suit
                sta SuitCmp
                lda Value
                sta ValueCmp
                lda UpperCard
                jsr GetSuitAndValue
                ldx Value
                inx
                cpx ValueCmp
                bne move_rejected
                lda Suit
                eor SuitCmp
                and #2
                beq move_rejected
move_allowed    sec
                rts
move_rejected   clc
                rts

; X = foundation suit, A = source's last card (as in ToAcesTransfer).
CanPlaceOnAce   cpx #4
                bcs move_rejected
                sta MoveCandidate
                txa
                pha
                lda MoveCandidate
                jsr GetSuitAndValue
                pla
                tax
                cpx Suit
                bne move_rejected
                lda Aces,x
                cmp #$ff
                beq check_first_ace
                clc
                adc #1
                cmp MoveCandidate
                beq move_allowed
                clc
                rts
check_first_ace lda Value
                beq move_allowed
                clc
                rts

; Called on every MainLoop iteration, including after selection, Undo and
; mode changes without any mouse movement. Read logical coordinates so the
; arrow tip and the hand's raised fingertip keep exactly the same hotspot.
UpdateMousePointer
                php
                sei
                jsr ComputeMousePointer
                plp
                rts
; The timer IRQ also uses the division scratch byte; keep validation atomic.
ComputeMousePointer
                lda GameMode
                beq pointer_normal_mode
                jmp ShowArrowPointer
pointer_normal_mode
                lda bSelected
                bne pointer_selected
                jmp ShowArrowPointer
pointer_selected
                ; Transfers also need space for their three-byte undo record.
                lda UndoStackPtr
                clc
                adc #3
                tax
                lda UndoStackPtr+1
                adc #0
                cmp #>UNDO_STACK_END
                bcc pointer_has_history
                bne ShowArrowPointer
                cpx #0
                bne ShowArrowPointer
pointer_has_history
                jsr CapturePointerPosition
                lda PointerY
                cmp #12
                bcc ShowArrowPointer
                jsr GetTableauPointerTarget
                bcs pointer_tableau
                cpx #7
                beq pointer_foundation
                jmp ShowArrowPointer
pointer_tableau
                ; The target column remains usable below its last card,
                ; all the way to the bottom of the playing area.
                jsr CanPlaceOnPile
                bcs ShowHandPointer
ShowArrowPointer
                lda #<SP_Mouse0
                ldx #<SP_Mouse1
                ldy #offsetx
                bne set_pointer
ShowHandPointer lda #<SP_Hand1 ; Outer contour uses black sprite 0.
                ldx #<SP_Hand0 ; Inner fill uses white sprite 1.
                ldy #offsetx-4
set_pointer     cmp SPRPTR_0
                beq pointer_unchanged
                sta SPRPTR_0
                stx SPRPTR_1
                sty PointerXOffset
                jmp boundmus
pointer_unchanged
                rts

pointer_foundation
                jsr IsPointerInFoundationWidth
                bcc ShowArrowPointer
                lda PointerY
                cmp #76
                bcs ShowArrowPointer
                ldx PileFrom
                jsr GetPileInfo
                ldy PileLength
                beq ShowArrowPointer
                dey
                lda ($02),y
                sta MoveCandidate
                lda PointerY
                sec
                sbc #12
                lsr
                lsr
                lsr
                lsr
                tax
                lda MoveCandidate
                jsr CanPlaceOnAce
                bcs ShowHandPointer
                jmp ShowArrowPointer

; Snapshot the logical hotspot, independently of the current pointer shape.
CapturePointerPosition
                php
                sei
                lda musposx
                sta PointerX
                lda musposx+1
                sta PointerXHi
                lda musposy
                sta PointerY
                plp
                rts

; Shared by hover and mouse/joystick drops. X = column; the full 40-pixel
; column includes four pixels beside each card. Y extends below the cards.
GetTableauPointerTarget
                ldx #0
                lda PointerXHi
                beq pointer_low_x
                ldx #6
                lda PointerX
                clc
                adc #16 ; x - 240 for screen coordinates 256..319.
                bcc pointer_column
pointer_low_x   lda PointerX
pointer_column  cmp #40
                bcc pointer_check_column
                sec
                sbc #40
                inx
                bne pointer_column
pointer_check_column
                cpx #7
                bcs pointer_outside
                sec
                rts
pointer_outside clc
                rts

IsPointerInFoundationWidth
                lda PointerXHi
                cmp #1
                bne pointer_outside
                lda PointerX
                cmp #24 ; screen x = 280, four pixels left of the card.
                bcc pointer_outside
                cmp #64 ; screen x = 320, four pixels right of the card.
                bcs pointer_outside
                sec
                rts

PointerXOffset  !byte offsetx
PointerX        !byte 0
PointerXHi      !byte 0
PointerY        !byte 0
MoveCandidate   !byte 0
