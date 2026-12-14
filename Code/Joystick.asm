!zone Joystick
bFirePressed    !byte 0
dx              !byte 0 ; joystick directions
dy              !byte 0
Joystick        jsr ProcessJoystick
                rts


ProcessJoystick jsr JoyDecoder
                bcs NoFire
                ;Fire pressed
                lda bFirePressed
                bne OnlyMove;fire was also pressed before
                lda #1;fire not pressed before
                sta bFirePressed
                sta bLBtnPress
                jmp OnlyMove
NoFire          ;Fire not pressed
                lda bFirePressed
                beq OnlyMove;fire was also not pressed before
                lda #0;fire was pressed before
                sta bFirePressed
                lda #1
                sta bLBtnRelease

OnlyMove        lda dx
                ora dy
                beq JoyMoveDone

                lda #1
                sta bMoved

                ; X movement
                lda dx
                beq JoyMoveY
                bmi JoyMoveLeft

;JoyMoveRight    
                clc
                lda musposx
                adc #4
                sta musposx
                lda musposx+1
                adc #0
                sta musposx+1
                jmp JoyMoveY

JoyMoveLeft     sec
                lda musposx
                sbc #4
                sta musposx
                lda musposx+1
                sbc #0
                sta musposx+1

                ; Y movement
JoyMoveY        lda dy
                beq JoyMoveDone
                bmi JoyMoveUp

;JoyMoveDown     
                clc
                lda musposy
                adc #4
                sta musposy
                lda musposy+1
                adc #0
                sta musposy+1
                jmp JoyMoveDone

JoyMoveUp       sec
                lda musposy
                sbc #4
                sta musposy
                lda musposy+1
                sbc #0
                sta musposy+1

JoyMoveDone     rts

JoyDecoder      lda $dc00     ; get input from port 2 only
                ldy #0        ; this routine reads and decodes the
                ldx #0        ; joystick/firebutton input data in
                lsr           ; the accumulator. this least significant
                bcs djr0      ; 5 bits contain the switch closure
                dey           ; information. if a switch is closed then it
djr0            lsr           ; produces a zero bit. if a switch is open then
                bcs djr1      ; it produces a one bit. The joystick dir-
                iny           ; ections are right, left, forward, backward
djr1            lsr           ; bit3=right, bit2=left, bit1=backward,
                bcs djr2      ; bit0=forward and bit4=fire button.
                dex           ; at rts time dx and dy contain 2's compliment
djr2            lsr           ; direction numbers i.e. $ff=-1, $00=0, $01=1.
                bcs djr3      ; dx=1 (move right), dx=-1 (move left),
                inx           ; dx=0 (no x change). dy=-1 (move up screen),
djr3            lsr           ; dy=1 (move down screen), dy=0 (no y change).
                stx dx        ; the forward joystick position corresponds
                sty dy        ; to move up the screen and the backward
                rts           ; position to move down screen.
                              ;
                              ; at rts time the carry flag contains the fire
                              ; button state. if c=1 then button not pressed.
                              ; if c=0 then pressed.

