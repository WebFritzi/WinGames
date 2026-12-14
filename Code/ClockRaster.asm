!zone ClockRaster
; Row 24 is fetched normally at 243 with black clock-tail cells. A second
; badline at 247 reloads the same row, its white frame colors and four-row
; replacement characters. The alternate screen keeps sprite pointers intact.
PrepareClockLowerRow
                lda #CL_BLACK
                sta $dbe2
                sta $dbe3
                sta $dbe4
                sta $dbe5
                sta $dbe6
                ; Unrolled copies keep the 244 IRQ reachable with eight active
                ; sprites; indexed loops leave too little time before 247.
                !for .sprite,0,7 {
                    lda SPRPTR_0+.sprite
                    sta ClockLowerScreen+$3f8+.sprite
                }
                lda TaskbarButtonState
                bne ClockLowerDown
                !for .cell,0,6 {
                    lda ClockLowerUpChars+.cell
                    sta ClockLowerScreen+$3c0+.cell
                }
                rts
ClockLowerDown
                !for .cell,0,6 {
                    lda ClockLowerDownChars+.cell
                    sta ClockLowerScreen+$3c0+.cell
                }
                rts

ClockLowerUpChars   !byte $f5,$f6,$f6,$f6,$f6,$f7,$f8
ClockLowerDownChars !byte $fc,$f7,$f7,$f7,$f7,$f7,$f8

EnableClockLowerRow
                lda $d011
                and #%01111000
                ora #7; force the final possible badline at raster 247
                sta $d011
                lda #$e8; screen $3800, original charset $2000
                sta $d018
                lda #CL_WHITE
                sta $dbe2
                sta $dbe3
                sta $dbe4
                sta $dbe5
                sta $dbe6
                rts

RestoreClockRaster
                lda #$18; screen $0400, charset $2000
                sta $d018
                lda $d011
                and #%01111000
                ora #3
                sta $d011
                rts
