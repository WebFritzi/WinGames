; Expects scr pos in Y,X
; Output: scr mem adr in FDFE
PosToScrMem     sty dummy
                lda ScrTabLo,x
                clc
                adc dummy
                sta $fd
                lda ScrTabHi,x
                adc #0
                sta $fe
                rts

; Returns Mouse pos in scr coords in Rect
MouseToScr      lda $d000
                sec
                sbc PointerXOffset
                sta Rect
                lda $d010
                and #%00000001
                sbc #0
                lsr; carry or not!
                lda Rect
                ror
                lsr
                lsr
                sta Rect

                lda $d001
                sec
                sbc #50
                lsr
                lsr
                lsr
                sta Rect+1
                rts

; Selection belongs to the press; an existing selection is dropped at release.
; Both snapshots survive movement while waiting for the double-click timer.
ReleaseToScr    php
                sei
                ldx #0
                lda bSelected
                bne SnapshotToScr
                ldx #3
                bne SnapshotToScr
PressToScr      php
                sei
                ldx #3
SnapshotToScr   lda ReleasedX,x
                sta PointerX
                sta Rect
                lda ReleasedX+1,x
                sta PointerXHi
                lsr
                lda Rect
                ror
                lsr
                lsr
                sta Rect
                lda ReleasedY,x
                sta PointerY
                lsr
                lsr
                lsr
                sta Rect+1
                lda PointerY
                clc
                adc #offsety
                sta Rect+2
                plp
                rts

ClearDB         ldx #119
loopclrdb       lda #160
                sta DBScrMap,x
                lda #CL_DARKGREEN
                sta DBColMap,x
                dex
                bpl loopclrdb
                rts

SaveScreen      ldy #3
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

; Expects color in Y
ClearScreen     ldx #0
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

;;Expects
;;char in A
;;color in clr
;;Scr Pos in xPos,yPos
clr             !byte 0
;DrawCharColor   pha
;                ldy xPos
;                ldx yPos
;                lda ScrTabLo,x
;                sta $fb
;                lda ScrTabHi,x
;                sta $fc
;                pla
;                sta ($fb),y
;                
;                lda ColorTabHi,x
;                sta $fc
;                lda clr
;                sta ($fb),y
;                rts
                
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
                

; Expects:
;  map mem pos in $fb
;  map height in MapHeight
;  yPosDB (offset)
DrawMapToDB     lda #<DBScrMap
                sta $fd
                lda #>DBScrMap
                sta $fe
                lda yPosDB
                asl
                asl
                clc
                adc yPosDB
                tay
                jsr AddYtoFDFE
                
                lda #<DBColMap
                sta $04
                lda #>DBColMap
                sta $05
                jsr AddYto0405
                
                ldx MapHeight
                dex
                stx counter
outer_draw1     lda #5
                tay
                dey
draw_map1       lda ($fb),y
                sta ($fd),y
                ; Adjust color---------
                tax
                lda Colors,x
                sta ($04),y
                ;----------------------
                dey
                bpl draw_map1
                
                ldy #5
                jsr AddYtoFBFC
                jsr AddYtoFDFE
                jsr AddYto0405
                dec counter
                bpl outer_draw1
                rts

; Uses internally: $04/$05 (for color mem ptr)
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

