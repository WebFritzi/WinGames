!zone Mouse
dc_delay = 15;13 ; double click delay
acc      = 1     ; accelaration
ProcessDblClk   !byte 1; If set, processes double clicks
;---------------------------------
potx     = sid+$19
poty     = sid+$1a
maxx     = 319 ;Screen Width
maxy     = 199 ;Screen Height
offsetx  = 24  ;Sprite left border edge
offsety  = 50  ;Sprite top  border edge
musposx         !word 160
musposy         !word 100
old_yPos        !byte 0
old_xPos        !byte 0
dc_counter      !byte 0
block_release   !byte 0
IsLBtnPressed   !byte 0; documents fire press at any time
ReleasePending  !byte 0
ReleasedX       !word 0
ReleasedY       !byte 0
; Keep these three bytes directly after ReleasedX/Y for indexed hit testing.
PressedX        !word 0
PressedY        !byte 0

Mouse           lda ProcessDblClk
                beq +
                lda dc_counter
                beq +
                dec dc_counter
                lda dc_counter
                bne +
                ; time's up
                lda IsLBtnPressed
                bne +
                lda #1
                sta bLBtnRelease
+               jsr GetClicks
                jsr scanmovs
                jsr boundmus
                ; Save the physical release after both input devices have
                ; updated/clamped the hotspot, before the double-click wait.
                lda ReleasePending
                beq release_saved
                lda #0
                sta ReleasePending
                jsr SaveReleasePosition
release_saved   rts

SavePressPosition
                lda musposx
                sta PressedX
                lda musposx+1
                sta PressedX+1
                lda musposy
                sta PressedY
                rts

SaveReleasePosition
                lda musposx
                sta ReleasedX
                lda musposx+1
                sta ReleasedX+1
                lda musposy
                sta ReleasedY
                rts

;---------------------------------------
GetClicks       lda $dc01
                cmp #$ef
                bne noFire
                ;Fire pressed
                lda IsLBtnPressed
                bne out_here;fire was also pressed before
                ;fire was not pressed before
                lda #1
                sta IsLBtnPressed
                jsr SavePressPosition
                lda ProcessDblClk
                beq +
                lda dc_counter
                bne dblclk
                lda #dc_delay
                sta dc_counter
                ; event click
+               lda #1
                sta bLBtnPress
                rts
dblclk          ; event double click
                lda #1
                sta bDblClk
                sta block_release
                lda #0
                sta dc_counter
                rts
noFire          ;Fire not pressed
                lda IsLBtnPressed
                beq out_here;fire was also not pressed before
                ;fire was pressed before
                lda #0
                sta IsLBtnPressed
                lda #1
                sta ReleasePending
                lda ProcessDblClk
                beq +
                lda dc_counter
                bne out_here
                lda block_release
                bne ++
+               lda #1
                sta bLBtnRelease
++              lda #0
                sta block_release
out_here        rts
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
                ror    ;remove noise bit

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
                adc PointerXOffset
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


