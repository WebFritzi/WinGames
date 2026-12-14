!zone Mouse
acc      = 1   ; acceleration, as in Freecell
potx     = sid+$19
poty     = sid+$1a
maxx     = 319
maxy     = 199
offsetx  = 24
offsety  = 50
musposx         !word 160
musposy         !word 100
old_yPos        !byte 0
old_xPos        !byte 0
IsLBtnPressed   !byte 0
IsRBtnPressed   !byte 0

Mouse           jsr scanmovs; read POTX/POTY while port 1 is selected
                ; Keep keyboard rows out of both mouse button samples.
                lda #$ff
                sta $dc00
                jsr GetClicks
                jsr boundmus
                lda #$7f
                sta $dc00; select port 1 for the next POT conversion
                rts

GetClicks       lda $dc01
                and #$10; left mouse button, independent of other bits
                bne noLbtn
                lda IsLBtnPressed
                bne checkRight
                lda #1
                sta IsLBtnPressed
                sta bLBtnPress
                jmp checkRight
noLbtn          lda IsLBtnPressed
                beq checkRight
                lda #0
                sta IsLBtnPressed
                lda #1
                sta bLBtnRelease
checkRight      lda $dc01
                and #$01; right mouse button, independent of the left button
                bne noRbtn
                lda IsRBtnPressed
                bne clicks_done
                lda #1
                sta IsRBtnPressed
                sta bRBtnPress
                rts
noRbtn          lda IsRBtnPressed
                beq clicks_done
                lda #0
                sta IsRBtnPressed
                lda #1
                sta bRBtnRelease
clicks_done     rts
;---------------------------------------

scanmovs        ;--- X Axis ---
                lda potx
oldpotx         ldy #0
                jsr movechk
                beq noxmove

                sty oldpotx+1

                clc
                adc musposx
                sta musposx
                txa            ;upper 8-bits
                adc musposx+1
                sta musposx+1
noxmove         ;--- Y Axis ---
                lda poty
oldpoty         ldy #0
                jsr movechk
                beq noymov

                sty oldpoty+1

                clc
                eor #$ff       ;Reverse Sign
                adc #1

                clc
                adc musposy
                sta musposy
                txa            ;Upper 8-bits
                eor #$ff       ;Reverse Sign
                adc musposy+1
                sta musposy+1
noymov          rts
;---------------------------------------
movechk         ;Y -> Old Pot Value
                ;A -> New Pot Value
                sty oldvalue+1
                tay
                sec

oldvalue        sbc #$ff
                and #%01111111
                cmp #%01000000
                bcs neg

                lsr    ;remove noise bit
                beq nomove

                cmp #acc ;Acceleration Speed
                bcc *+3
                asl    ;X2

                ldx #0
                cmp #0

                ;A > 0
                ;X = 0 (sign extension)
                ;Y = newvalue
                ;Z = 0

                rts

neg             ora #%10000000
                cmp #$ff
                beq nomove

                sec    ;Keep hi negative bit
                ror   ;remove noise bit

                cmp #256-acc ;Acceleration Speed
                bcs *+3
                asl        ;X2

                ldx #$ff

                ;A < 0
                ;X = $ff (sign extension)
                ;Y = newvalue
                ;Z = 0

                ;fallthrough

nomove          ;A = -
                ;X = -
                ;Y = -
                ;Z = 1
                rts

;---------------------------------------
boundmus        ldx musposx+1
                bmi zerox
                beq chky

                ldx #maxx-256
                cpx musposx
                bcs chky

                stx musposx
                bcc chky

zerox           ldx #0
                stx musposx
                stx musposx+1

chky            ldy musposy+1
                bmi zeroy
                beq loychk

                dec musposy+1
                ldy #maxy
                sty musposy
                bne movemus

loychk          ldy #maxy
                cpy musposy
                bcs movemus

                sty musposy
                bcc movemus

zeroy           ldy #0
                sty musposy
                sty musposy+1

movemus         lda xPos0
                sta old_xPos
                
                clc
                lda musposx
                adc #offsetx
                sta xPos0
                sta xPos1
                
                lda musposx+1
                adc #0
                beq clearxhi

                ;set x sprite pos high
                lda xposmsb
                ora #%00000011         
                bne *+7
         
clearxhi        ;set x sprite pos low
                lda xposmsb
                and #%11111100
                sta xposmsb
                
                lda xPos0
                cmp old_xPos
                beq make_ymove
                lda #1
                sta bMoved

make_ymove      lda yPos0
                sta old_yPos
                
                clc
                lda musposy
                adc #offsety
                sta yPos0
                sta yPos1

                cmp old_yPos
                beq no_ymove
                lda #1
                sta bMoved
no_ymove        rts

;---------------------------------------


