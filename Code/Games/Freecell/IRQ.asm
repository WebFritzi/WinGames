!zone IRQ
CIA_IRQ         jsr RequestTimer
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
                jsr Joystick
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
display_time    lda Seconds
                jsr ByteToDeciChar
                lda DigitHi
                sta SCRMEM+$26
                lda DigitLo
                sta SCRMEM+$27
                lda Minutes
                jsr ByteToDeciChar
                lda DigitHi
                sta SCRMEM+$23
                lda DigitLo
                sta SCRMEM+$24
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

