!zone MousePointer
; Shared by hover and drops. Carry set means legal. These routines leave the
; cards, selected head/index, source/target and undo history unchanged.
; X = tableau target, UpperCard = first card of the selected sequence.
CanPlaceOnPile  lda #0
                sta MoveTooMany
                cpx #8
                bcs MoveRejected
                cpx PileFrom
                beq MoveRejected
                stx MoveTarget
                jsr GetPileInfo
                ldy PileLength
                beq CheckMoveCount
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
                bne MoveRejected
                lda Suit
                eor SuitCmp
                and #2
                beq MoveRejected
CheckMoveCount  ldx MoveTarget
                jsr GetTransferable
                ldx PileFrom
                lda PileLengths,x
                sec
                sbc PileIndexFrom
                beq MoveRejected
                bcc MoveRejected
                sta MoveCount
                cmp Transferable
                bcc MoveAllowed
                beq MoveAllowed
                inc MoveTooMany
MoveRejected    clc
                rts
MoveAllowed     sec
                rts

; X = repository target (8..11). Like the existing transfer, move the source's
; last card even when a longer sequence is selected.
CanPlaceInCell  cpx #8
                bcc MoveRejected
                cpx #12
                bcs MoveRejected
                cpx PileFrom
                beq MoveRejected
                lda PileLengths,x
                bne MoveRejected
                sec
                rts

; X = foundation suit (0..3), A = source's last card.
CanPlaceOnAce   cpx #4
                bcs MoveRejected
                sta MoveCandidate
                txa
                pha
                lda MoveCandidate
                jsr GetSuitAndValue
                pla
                tax
                cpx Suit
                bne MoveRejected
                lda Aces,x
                cmp #$ff
                beq CheckFirstAce
                clc
                adc #1
                cmp MoveCandidate
                beq MoveAllowed
                clc
                rts
CheckFirstAce   lda Value
                beq MoveAllowed
                clc
                rts

GetSourceLastCard
                ldx PileFrom
                jsr GetPileInfo
                ldy PileLength
                dey
                lda ($02),y
                rts

; Like Solitaire, only the foundation under the hotspot accepts the card.
DropOnFoundation
                lda #5
                sta modulo
                lda MouseInfo
                jsr Mod
                txa
                sec
                sbc #4
                pha
                jsr GetSourceLastCard
                sta MoveCandidate
                pla
                tax
                lda MoveCandidate
                jsr CanPlaceOnAce
                bcc RejectFoundationDrop
                jmp ToAcesTransfer
RejectFoundationDrop
                lda #0
                sta result
                jmp DeselUpdate

; Refresh even without movement: selection, transfers, Undo and mode changes
; must immediately restore the right shape. Snapshot and sprite update are
; atomic with respect to the input IRQ.
UpdateMousePointer
                php
                sei
                jsr ComputeMousePointer
                plp
                rts
ComputeMousePointer
                lda GameMode
                ora bSelected
                beq ShowArrowPointer
                lda GameMode
                bne ShowArrowPointer
                jsr CapturePointerPosition
                lda PointerY
                cmp #8
                bcc ShowArrowPointer
                jsr GetPointerColumn
                lda PointerY
                cmp #32
                bcc PointerInTopRow
                ; Like Solitaire, the whole 40-pixel column remains a target
                ; below the cards, all the way to the bottom of the screen.
                jsr CanPlaceOnPile
                bcs ShowHandPointer
ShowArrowPointer
                lda #<SP_Mouse0
                ldx #<SP_Mouse1
                ldy #offsetx
                bne SetPointer
ShowHandPointer lda #<SP_Hand1 ; black contour in sprite 0
                ldx #<SP_Hand0 ; white fill in sprite 1
                ldy #offsetx-4 ; raised fingertip keeps the arrow's hotspot
SetPointer      cmp SPRPTR_0
                beq PointerUnchanged
                sta SPRPTR_0
                stx SPRPTR_1
                sty PointerXOffset
                jmp boundmus
PointerUnchanged
                rts

PointerInTopRow cpx #4
                bcs PointerInAces
                txa
                clc
                adc #8
                tax
                jsr CanPlaceInCell
                bcs ShowHandPointer
                bcc ShowArrowPointer
PointerInAces   txa
                sec
                sbc #4
                pha
                jsr GetSourceLastCard
                sta MoveCandidate
                pla
                tax
                lda MoveCandidate
                jsr CanPlaceOnAce
                bcs ShowHandPointer
                bcc ShowArrowPointer

; Logical hotspot, independent of the current pointer shape.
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

; Both shapes store the same canonical arrow coordinates in MouseInfo. This
; keeps pending clicks valid even if the pointer shape changes before dispatch.
CaptureClickPosition
                jsr CapturePointerPosition
                lda PointerX
                clc
                adc #offsetx
                sta MouseInfo+2
                lda PointerXHi
                adc #0
                sta MouseInfo+4
                lda PointerXHi
                lsr
                lda PointerX
                ror
                lsr
                lsr
                sta MouseInfo
                lda PointerY
                clc
                adc #offsety
                sta MouseInfo+3
                lda PointerY
                lsr
                lsr
                lsr
                sta MouseInfo+1
                rts

; Same full-width target columns as Solitaire, including the four pixels
; beside either card edge. All eight columns belong to the tableau here.
GetPointerColumn
                ldx #0
                lda PointerXHi
                beq PointerLowX
                ldx #6
                lda PointerX
                clc
                adc #16 ; x - 240 for screen coordinates 256..319
                bcc PointerColumn
PointerLowX     lda PointerX
PointerColumn   cmp #40
                bcc PointerColumnDone
                sec
                sbc #40
                inx
                bne PointerColumn
PointerColumnDone
                rts

PointerXOffset  !byte offsetx
PointerX        !byte 0
PointerXHi      !byte 0
PointerY        !byte 0
MoveCandidate   !byte 0
MoveTarget      !byte 0
MoveCount       !byte 0
MoveTooMany     !byte 0
