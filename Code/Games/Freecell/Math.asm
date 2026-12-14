!zone Math
; Expects byte in A
; Converts a byte to a displayable number
; in terms of two digits, DigitLo and DigitHi
; Ex.: A = $13
; DigitLo = "9", DigitHi = "1" (both as chars)
ByteToDeciChar  ldx #0
-               cmp #10
                bcc +
                sec
                sbc #10
                inx
                bne -
+               clc
                adc #48
                sta DigitLo
                txa
                clc
                adc #48
                sta DigitHi
                rts

                
AddYXtoFBFC     tya
                clc
                adc $fb
                sta $fb
                txa
                adc $fc
                sta $fc
                rts
                
AddYto0203      tya
                clc
                adc $02
                sta $02
                lda $03
                adc #0
                sta $03
                rts
                
AddYto0405      tya
                clc
                adc $04
                sta $04
                lda $05
                adc #0
                sta $05
                rts
                
AddYtoFBFC      tya
                clc
                adc $fb
                sta $fb
                lda $fc
                adc #0
                sta $fc
                rts
                
AddYtoFDFE      tya
                clc
                adc $fd
                sta $fd
                lda $fe
                adc #0
                sta $fe
                rts

;SubtractYFromFDFE  
;                sty factor
;                lda $fd
;                sec
;                sbc factor
;                sta $fd
;                lda $fe
;                sbc #0
;                sta $fe
;                rts

modulo          !byte 0
;a <- a mod [modulo], x <- a div [modulo]
Mod             sec
                ldx #$ff
mod_loop        inx
                sbc modulo
                bcs mod_loop
                adc modulo
                rts

Random          lda $dc04  ;Low-Byte  von Timer A aus dem CIA-1
                eor $dc05  ;High-Byte von Timer A aus dem CIA-1
                eor $dd04  ;Low-Byte  von Timer A aus dem CIA-2
                adc $dd05  ;High-Byte von Timer A aus dem CIA-2
                eor $dd06  ;Low-Byte  von Timer B aus dem CIA-2
                eor $dd07  ;High-Byte von Timer B aus dem CIA-2
                rts

