!zone Preparations
ColTable        !byte 198,146,133,131,140,182,180

ChangeColor     ldx #6
-               ldy ColTable,x
                sta Colors,y
                dex
                bpl -
                rts

Welcome         ; Bkg and frame colors
                lda #CL_WHITE
                sta $d021
                lda #CL_DARKGREEN
                sta $d020

                lda #<WhosTheKing
                sta $fb
                lda #>WhosTheKing
                sta $fc
                lda #40
                sta MapWidth
                lda #25
                sta MapHeight
                lda #$00
                sta $fd
                lda #$04
                sta $fe
                lda #CL_DARKGREEN
                jsr ChangeColor
                jsr DrawMap
                lda #CL_RED
                jsr ChangeColor

input           lda $dc00
                and #$10
                beq wait_release

                lda $dc01
                and #$10
                beq wait_release

                jsr $ffe4
                cmp #32
                bne input

wait_release    lda $dc00
                and #$10
                beq wait_release

                lda $dc01
                and #$10
                beq wait_release

                lda $cb
                cmp #$40
                bne wait_release
                rts
;input           lda $dc00
;                cmp #111
;                beq +
;                lda $dc01
;                cmp #$ef
;                beq +
;                jsr $ffe4
;                beq input
;                cmp #32
;                bne input
;-               lda $cb
;                cmp #$40
;                bne -
;+               rts

;Once called, never changes
SetGlobals      jsr ConfigKernal

                ;; MultiColor off
                ;lda $d016
                ;and #%11101111
                ;sta $d016

                jsr DisableSTOP

                ;; VIC bank 1
                ;lda $dd02
                ;ora #%00000011
                ;sta $dd02
                ;lda $dd00
                ;and #%11111100
                ;ora #%00000010
                ;sta $dd00

                ;Install mouse pointer sprites
                lda #<SP_Mouse0
                sta SPRPTR_0
                lda #<SP_Mouse1
                sta SPRPTR_1
                lda #CL_BLACK
                sta col0
                lda #CL_WHITE
                sta col1
                lda #100
                sta VIC
                sta VIC+2
                sta VIC+1
                sta VIC+3
                lda #%00000011
                sta VIC+21
                
                ; Install separator sprite
                lda #<SP_Separator
                sta SPRPTR_2
                sta SPRPTR_3
                lda #1
                sta col2
                lda #0
                sta col3
                ldx #182
                stx VIC+4
                inx
                stx VIC+6
                ldx #66
                stx VIC+5
                inx
                stx VIC+7
                
                ; Install menu item highliter sprite
                lda #<SP_MenuItemHighliter
                sta SPRPTR_4
                sta SPRPTR_5
                lda #2
                sta col4
                sta col5
                ;stretch
                lda #%00110000
                sta VIC+29; stretch X
                ;select box behind text
                lda #%00110000
                sta VIC+27
                lda VIC+16
                and #%00000011
                sta VIC+16
                
                lda #15
                sta sid+24
                lda #CL_BLACK
                sta $d020
                lda #CL_WHITE
                sta $d021
                
                ; Prepare ScrTabLo/Hi
                ldx #0
                lda #<SCRMEM
                sta ScrTabLo,x
                lda #>SCRMEM
                sta ScrTabHi,x
fill_scrtab     lda ScrTabLo,x
                clc
                adc #40
                inx
                sta ScrTabLo,x
                dex
                lda ScrTabHi,x
                adc #0
                inx
                sta ScrTabHi,x
                cpx #24
                bcc fill_scrtab
                
                ;Prepare DBTables (DB = Double Buffer)
                ldy #5
                ldx #0
                lda #<DBScrMap
                sta $fb
                lda #>DBScrMap
                sta $fc
                
loopscrtab      lda $fb
                sta DBScrTabLo,x
                lda $fc
                sta DBScrTabHi,x
                jsr AddYtoFBFC; in this case, it's 5
                inx
                cpx #25
                bcc loopscrtab
                
                ldx #0
                lda #<DBColMap
                sta $fb
                lda #>DBColMap
                sta $fc
                
loopcoltab      lda $fb
                sta DBColTabLo,x
                lda $fc
                sta DBColTabHi,x
                jsr AddYtoFBFC; in this case, it's 5
                inx
                cpx #25
                bcc loopcoltab
                rts


Initialize      jsr ClearCardIdentify
                lda #0
                sta IsRBtnPressed
                sta bRBtnPress
                sta PileViewOffset
                sta dc_counter
                sta PendingSelection
                sta SuppressRelease
                sta bSelected
                sta WonFlag
                sta PlayAgainFlag
                sta ExitPending
                lda #1
                sta TimerOn
                sta MayUndo
                lda #60
                sta Timer
                lda #255
                sta SelMenuIndex
                ; init time, all pile lenghts
                ldx #8
                lda #0
                sta Seconds
                sta Minutes
init_rep        sta PileLengths,x
                inx
                cpx #16
                bcc init_rep
                ; init aces
                lda #$ff
                ldx #3
init_aces       sta Aces,x
                dex
                bpl init_aces
                ; Normal game mode
                lda #GM_NORMAL
                sta GameMode
                ; Set ActionStackPtr
                lda #<ActionStack
                sta ActionStackPtr
                lda #>ActionStack
                sta ActionStackPtr+1
                jsr ShowArrowPointer
                rts

