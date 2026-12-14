!zone IRQ
CIA_IRQ         lda WinAnimActive
                beq game_irq
                ; Keep the KERNAL keyboard scan/clock, but leave the bitmap
                ; renderer's scratch pointers and input state alone.
                jmp std_irq
game_irq        jsr RequestTimer
                ; Rattle Sound
                lda RattleSoundOn
                beq +
                dec RattleCounter1
                lda RattleCounter1
                bne +
                ldx RattleCounter2
                lda Freqs,x
                sec
                sbc #20
                sta Freq
                jsr SimpleCardSound
                lda #RattleDelay
                sta RattleCounter1
                dec RattleCounter2
                lda RattleCounter2
                bne +
                lda #0
                sta RattleSoundOn
+               ; Mouse and Joystick
                ;lda MouseOn
                ;bne mouse
                jsr Joystick
                ;jmp std_irq
;mouse           
                jsr Mouse
                jmp std_irq


RequestTimer    lda TimerOn
                bne DoTimer
                rts
DoTimer         dec Timer
                beq TimerAction
                rts
TimerAction     lda #60
                sta Timer
                inc Seconds
                lda Seconds
                cmp #60
                bne display_time
                inc Minutes
                lda #0
                sta Seconds
                lda Minutes
                cmp #99
                bne display_time
                lda #0
                sta TimerOn
display_time    lda Stats_WithTimer
                bne +
                lda #32
                sta SCRMEM+35
                sta SCRMEM+36
                sta SCRMEM+37
                sta SCRMEM+38
                sta SCRMEM+39
                rts
+               lda Seconds
                jsr ByteToDeciChar
                lda DigitHi
                sta SCRMEM+38
                lda DigitLo
                sta SCRMEM+39
                lda Minutes
                jsr ByteToDeciChar
                lda DigitHi
                sta SCRMEM+35
                lda DigitLo
                sta SCRMEM+36
                lda #30
                sta SCRMEM+37
                rts

InstallIRQ      sei
                lda #<CIA_IRQ
                sta $0314
                lda #>CIA_IRQ
                sta $0315
                cli
                rts

RestoreIRQ      sei
                lda #$31
                sta $0314
                lda #$ea
                sta $0315
                cli
                rts

