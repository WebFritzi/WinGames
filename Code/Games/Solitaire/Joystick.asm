!zone Joystick
bFirePressed    !byte 0
dc_counter_joy  !byte 0

Joystick        lda dc_counter_joy
                beq +
                dec dc_counter_joy
                bne +
                ; time's up
                lda bFirePressed
                bne +
                lda #1
                sta bLBtnRelease
+               jsr ProcessJoystick
                rts


ProcessJoystick jsr JoyDecoder
                bcs NoFire
                ;Fire pressed
                lda bFirePressed
                bne OnlyMove;fire was also pressed before
                lda #1;fire not pressed before
                sta bFirePressed
                jsr SavePressPosition
                lda dc_counter_joy
                bne joydblclk
                lda #dc_delay
                sta dc_counter_joy
                ; event click
                lda #1
                sta bLBtnPress
                jmp OnlyMove
joydblclk       ; event double click
                lda #1
                sta bDblClk
                sta block_release
                lda #0
                sta dc_counter_joy
                rts
NoFire          ;Fire not pressed
                lda bFirePressed
                beq OnlyMove;fire was also not pressed before
                lda #0;fire was pressed before
                sta bFirePressed
                lda #1
                sta ReleasePending
                lda dc_counter_joy
                bne OnlyMove
                lda block_release
                bne +
                lda #1
                sta bLBtnRelease
+               lda #0
                sta block_release

OnlyMove        lda dx
                ora dy
                beq no_joy_move

                lda #1
                sta bMoved

                ; X movement
                lda dx
                beq joy_y
                bmi joy_left

;joy_right       
                clc
                lda musposx
                adc #4
                sta musposx
                bcc joy_y
                inc musposx+1
                jmp joy_y

joy_left        sec
                lda musposx
                sbc #4
                sta musposx
                bcs joy_y
                dec musposx+1

joy_y           ; Y movement
                lda dy
                beq no_joy_move
                bmi joy_up

;joy_down       
                clc
                lda musposy
                adc #4
                sta musposy
                bcc no_joy_move
                inc musposy+1
                jmp no_joy_move

joy_up          sec
                lda musposy
                sbc #4
                sta musposy
                bcs no_joy_move
                dec musposy+1

no_joy_move     rts

;OnlyMove        lda dx
;                ora dy
;                bne move
;                rts
;move            lda #1
;                sta bMoved
;                lda dx
;                asl
;                asl
;                clc
;                adc VIC
;                sta VIC
;                sta VIC+2
;                lda dx
;                bpl right
;                ;left
;                bcc ovf_lr
;                lda $d010
;                and #%00000011
;                bne change_y
;                lda VIC
;                cmp #24
;                bcs change_y
;                lda #24
;                sta VIC
;                sta VIC+2
;                jmp change_y
;right           bcs ovf_lr

;                lda $d010
;                and #%00000011
;                beq change_y
;                lda VIC
;                cmp #88
;                bcc change_y
;                lda #87
;                sta VIC
;                sta VIC+2
;                jmp change_y

;ovf_lr          lda $d010
;                eor #%00000011
;                sta $d010
;change_y        lda dy
;                asl
;                asl
;                clc
;                adc VIC+1
;                sta VIC+1
;                sta VIC+3
;                cmp #50
;                bcc correct_yup
;                cmp #250
;                bcs correct_ydown
;                rts
;correct_yup     lda #50
;                sta VIC+1
;                sta VIC+3
;                rts
;correct_ydown   lda #249
;                sta VIC+1
;                sta VIC+3
;                rts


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
                              

