!zone Graphics
;ExtBkgModeOn    lda $d011
;                ora #%01000000
;                sta $d011
;                ; Char set at $2800
;                lda $d018
;                and #%11110001
;                ora #%00001010
;                sta $d018
;                rts
;
;ExtBkgModeOff   lda $d011
;                and #%10111111
;                sta $d011
;                ; Char set at $2000
;                lda $d018
;                and #%11110001
;                ora #%00001000
;                sta $d018
;                rts

MultiColorOn    lda $d016
                ora #%00010000
                sta $d016
                rts

MultiColorOff   lda $d016
                and #%11101111
                sta $d016
                rts

GetMouseInfo    jsr MouseToScr
                lda VIC
                sta MouseInfo+2
                lda VIC+1
                sta MouseInfo+3
                lda VIC+16
                and #%00000001; only the mouse sprite's X high bit
                sta MouseInfo+4
                rts

;Returns Mouse pos in scr coords in MouseInfo, MouseInfo+1
MouseToScr      lda $d000
                sec
                sbc #24
                sta MouseInfo
                lda $d010
                sbc #0
                lsr
                lda MouseInfo
                ror
                lsr
                lsr
                sta MouseInfo

                lda $d001
                sec
                sbc #50
                lsr
                lsr
                lsr
                sta MouseInfo+1
                rts

; ;Expects scr pos in Y,X
; ;Output: scr mem adr in FDFE
; PosToScrMem     sty dummy
;                 lda ScrTabLo,x
;                 clc
;                 adc dummy
;                 sta $fd
;                 lda ScrTabHi,x
;                 adc #0
;                 sta $fe
;                 rts

ClearScreen     ldx #0
                ldy #CL_DARKBLUE
-               lda #47
                sta SCRMEM,x
                sta SCRMEM+$100,x
                sta SCRMEM+$200,x
                sta SCRMEM+$2e8,x ; nur bis 1000er-grenze
                tya         ; farbe
                sta $d800,x
                sta $d900,x
                sta $da00,x
                sta $dae8,x ; nur bis 1000er-grenze
                inx
                bne -
                rts

; Constants:
SMC_MapMemPos = draw_map+1
SMC_ScrMemPos = draw_map+4
SMC_ColMemPos = draw_map+11
SMC_AttribsPos = draw_map+8
; Expects:
;  map width in MapWidth
;  map height in MapHeight
;  map mem pos in SMC_MapMemPos
;  scr mem pos in SMC_ScrMemPos
DrawMap         ; Put color mem addr to SMC_col_row_mem
                lda SMC_ScrMemPos
                sta SMC_ColMemPos
                lda SMC_ScrMemPos+1; add #$d4 to SMC_ScrMemPos
                clc
                adc #$d4
                sta SMC_ColMemPos+1
                ; Start loop
                ldx MapHeight
                dex
                stx counter
outer_draw      ldy MapWidth
                dey
draw_map        lda $FFFF,y; fill with map row mem pos
                sta $FFFF,y; fill with scr row mem pos
                ; Adjust color---------
                tax
                lda Colors,x
                sta $FFFF,y; fill with col row mem pos
                ;----------------------
                dey
                bpl draw_map

                ; Update SMC_map_row_mem+1/2
                lda SMC_MapMemPos
                clc
                adc MapWidth
                sta SMC_MapMemPos
                lda SMC_MapMemPos+1
                adc #0
                sta SMC_MapMemPos+1
                ; Update SMC_scr/col_row_mem+1/2
                lda SMC_ScrMemPos
                clc
                adc #40
                sta SMC_ScrMemPos
                sta SMC_ColMemPos
                bcc +
                inc SMC_ScrMemPos+1
                inc SMC_ColMemPos+1

+               dec counter
                bpl outer_draw
                
                rts


; ;Expects:
; ; map mem pos in $fb
; ; map width in MapWidth
; ; map height in MapHeight
; ; fixed color in MapColor
; ; upper left screen mem location in $fd
; DrawMapFixedClr lda $fd
;                 pha
;                 sta $04
;                 lda $fe; add ($d800 - SCRMEM) to $fd/$fe
;                 pha
;                 clc
;                 adc #($d8 - >SCRMEM)
;                 sta $05
;                 ldx MapHeight
;                 dex
;                 stx counter
; outer_draw1     lda MapWidth
;                 tay
;                 dey
; draw_map1       lda ($fb),y
;                 sta ($fd),y
;                 ; Adjust color---------
;                 lda MapColor
;                 sta ($04),y 
;                 ;----------------------
;                 dey
;                 bpl draw_map1
                
;                 ; Update map mem pos
;                 lda MapWidth
;                 clc
;                 adc $fb
;                 sta $fb
;                 lda $fc
;                 adc #0
;                 sta $fc
;                 ; Update scr/col mem pos
;                 lda $fd
;                 clc
;                 adc #40
;                 sta $fd
;                 sta $04
;                 bcc +
;                 inc $fe
;                 inc $05
                
; +               dec counter
;                 bpl outer_draw1
;                 pla
;                 sta $fe
;                 pla
;                 sta $fd
;                 rts
; MapColor        !byte 0





