!zone Graphics
ClearDB         ldx #124
loopclrdb       lda #160
                sta DBScrMap,x
                lda #CL_DARKGREEN
                sta DBColMap,x
                dex
                bpl loopclrdb
                rts

;Returns Mouse pos in scr coords in MouseInfo
MouseToScr      lda $d000
                sec
                sbc PointerXOffset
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

SaveScreen      jsr ClearCardIdentify
                ldy #3
ss_outer        ldx #0
ss_inner        lda SCRMEM,x ; bb ll hh
                sta $c400,x ; bb ll hh
                lda $d800,x ; bb ll hh
                sta $c800,x ; bb ll hh
                dex
                bne ss_inner
                inc ss_inner+2
                inc ss_inner+5
                inc ss_inner+8
                inc ss_inner+11
                dey
                bpl ss_outer
                ; wiederherstellen
                lda #>SCRMEM
                sta ss_inner+2
                lda #$c4
                sta ss_inner+5
                lda #$d8
                sta ss_inner+8
                lda #$c8
                sta ss_inner+11
                rts
                
RestoreScreen   ldy #3
rs_outer        ldx #0
rs_inner        lda $c400,x ; bb ll hh
                sta SCRMEM,x ; bb ll hh
                lda $c800,x ; bb ll hh
                sta $d800,x ; bb ll hh
                dex
                bne rs_inner
                inc rs_inner+2
                inc rs_inner+5
                inc rs_inner+8
                inc rs_inner+11
                dey
                bpl rs_outer
                lda #$c4
                sta rs_inner+2
                lda #>SCRMEM
                sta rs_inner+5
                lda #$c8
                sta rs_inner+8
                lda #$d8
                sta rs_inner+11
                rts
                
ClearScreen     ldx #0
                ldy #CL_DARKGREEN
clear_loop      lda #160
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
                bne clear_loop
                rts

DrawMenu        lda #<MenuMap
                sta $fb
                lda #>MenuMap
                sta $fc
                lda #40
                sta MapWidth
                lda #1
                sta MapHeight
                lda #<SCRMEM
                sta $fd
                lda #>SCRMEM
                sta $fe
                jsr DrawMap
                rts

DrawRepAces     lda #<RepAcesMap
                sta $fb
                lda #>RepAcesMap
                sta $fc
                lda #40
                sta MapWidth
                lda #3
                sta MapHeight
                lda #<(SCRMEM+$28)
                sta $fd
                lda #>(SCRMEM+$28)
                sta $fe
                jsr DrawMap
                
                lda #%00001111
                sta VIC+21
                rts


clr             !byte 0
;Expects
;char in A
;color in clr
;Scr Pos in xPos,yPos
DrawCharColor   pha
                ldy xPos
                ldx yPos
                lda ScrTabLo,x
                sta $fb
                lda ScrTabHi,x
                sta $fc
                pla
                sta ($fb),y
                
                lda ColorTabHi,x
                sta $fc
                lda clr
                sta ($fb),y
                rts


;Expects
;char in A
;color in clr
;DB Pos in xPosDB,yPosDB
DrawCharColorDB pha
                ldy xPosDB
                ldx yPosDB
                lda DBScrTabLo,x
                sta $fb
                lda DBScrTabHi,x
                sta $fc
                pla
                sta ($fb),y

                lda DBColTabLo,x
                sta $fb                
                lda DBColTabHi,x
                sta $fc
                lda clr
                sta ($fb),y
                rts


;Expects scr pos in Y,X
;Output: scr mem adr in FDFE
PosToScrMem     sty dummy
                lda ScrTabLo,x
                clc
                adc dummy
                sta $fd
                lda ScrTabHi,x
                adc #0
                sta $fe
                rts


; Uses: $0203 (for color mem ptr)
; Expects:
;  map mem pos in $fb
;  map width in MapWidth
;  map height in MapHeight
;  upper left screen mem location in $fd
DrawMap         lda $fd
                sta $04
                lda $fe; add ($d800 - SCRMEM) to $fd/$fe
                clc
                adc #($d8 - >SCRMEM)
                sta $05
                ; Start loop
                ldx MapHeight
                dex
                stx counter
outer_draw      lda MapWidth
                tay
                dey
draw_map        lda ($fb),y
                sta ($fd),y
                ; Adjust color---------
                tax
                lda Colors,x
                sta ($04),y
                ;----------------------
                dey
                bpl draw_map
                
                ldy MapWidth
                jsr AddYtoFBFC
                ldy #40
                jsr AddYtoFDFE
                jsr AddYto0405
                
                dec counter
                bpl outer_draw
                
                rts
                
;                
;DrawMap         ; Put color mem addr to $02
;                lda $fd
;                sta $04
;                lda $fe; add $d4 to $fe
;                clc
;                adc #$d4
;                sta $05
;                ; Start loop
;                ldx MapHeight
;                dex
;                stx counter
;outer_draw      lda MapWidth
;                tay
;                dey
;draw_map        lda ($fb),y
;                sta ($fd),y
;                ; Adjust color---------
;                tax
;                lda Colors,x
;                sta ($04),y 
;                ;----------------------
;                dey
;                bpl draw_map
;                
;                ldy MapWidth
;                jsr AddYtoFBFC
;                ldy #40
;                jsr AddYtoFDFE
;                jsr AddYto0405
;                
;                dec counter
;                bpl outer_draw
;                
;                rts


;Expects:
; map mem pos in $fb
; map width in MapWidth
; map height in MapHeight
; fixed color in MapColor
; upper left screen mem location in $fd
DrawMapFixedClr lda $fd
                pha
                sta $04
                lda $fe; add ($d800 - SCRMEM) to $fd/$fe
                pha
                clc
                adc #($d8 - >SCRMEM)
                sta $05
                ldx MapHeight
                dex
                stx counter
outer_draw1     lda MapWidth
                tay
                dey
draw_map1       lda ($fb),y
                sta ($fd),y
                ; Adjust color---------
                lda MapColor
                sta ($04),y 
                ;----------------------
                dey
                bpl draw_map1
                
                ldy MapWidth
                jsr AddYtoFBFC
                ldy #40
                jsr AddYtoFDFE
                jsr AddYto0405
                
                dec counter
                bpl outer_draw1
                pla
                sta $fe
                pla
                sta $fd
                
                rts


;Expects:
; map mem pos in $fb
; map width in MapWidth
; map height in MapHeight
; upper left screen mem location in $fd
; color map in $02
DrawScrClrMap   lda $fd
                sta $04
                lda $fe; add ($d800 - SCRMEM) to $fd/$fe
                clc
                adc #($d8 - >SCRMEM)
                sta $05
                ldx MapHeight
                dex
                stx counter
outer_draw3     lda MapWidth
                tay
                dey
draw_map3       lda ($fb),y
                sta ($fd),y
                ; Adjust color---------
                lda ($02),y
                sta ($04),y
                ;----------------------
                dey
                bpl draw_map3
                
                ldy MapWidth
                jsr AddYtoFBFC
                jsr AddYto0203
                ldy #40
                jsr AddYto0405
                jsr AddYtoFDFE
                
                dec counter
                bpl outer_draw3
                
                rts

