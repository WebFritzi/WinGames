!zone Preparations
;Once called, never changes
SetGlobals      jsr ConfigKernal
                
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
                
                ; Install empty place sprite
                lda #<SP_EmptyPlace1
                sta SPRPTR_2
                lda #<SP_EmptyPlace2
                sta SPRPTR_3
                lda #CL_LIGHTGREEN
                sta col2
                sta col3
                ;y=134,   x=44
                lda #52
                sta VIC+4
                lda #60
                sta VIC+6
                lda #134
                sta VIC+5
                sta VIC+7
                
                ; Install menu item highliter sprite
                lda #<SP_MenuItemHighliter
                sta SPRPTR_4
                sta SPRPTR_5
                lda #2
                sta col4
                sta col5
                ;select box behind text
                lda #%00110000
                sta VIC+27
                
                ;Install button sprites
                lda #<SP_ButtonUL
                sta SPRPTR_6
                lda #<SP_ButtonLR
                sta SPRPTR_7
                lda #CL_LIGHTGREY
                sta col6
                lda #CL_DARKGREY
                sta col7
                ; stretch in x direction (also menu highlighter)
                lda #%11110000
                sta VIC+29
                lda #52
                sta VIC+12
                sta VIC+14
                lda #134
                sta VIC+13
                sta VIC+15
                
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

                ;Prepare DB line start tables (scr/col)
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
                cpx #24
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
                cpx #24
                bcc loopcoltab

                ;Prepare OneTwoThree
                lda #<One
                sta OneTwoThreeLo
                lda #>One
                sta OneTwoThreeHi
                lda #<Two
                sta OneTwoThreeLo+1
                lda #>Two
                sta OneTwoThreeHi+1
                lda #<Three
                sta OneTwoThreeLo+2
                lda #>Three
                sta OneTwoThreeHi+2
                rts


Initialize      jsr ResetUndo
                jsr ShowArrowPointer
                lda #0
                sta bSelected
                sta bMayFillEmAll
                ; Clear the transfer's card count.
                sta LastAction+2
                ; init time
                lda #0
                sta Seconds
                sta Minutes
                lda #1
                sta TimerOn
                lda #60
                sta Timer
                lda #255
                sta SelMenuIndex
                ; init aces
                lda #$ff
                ldx #3
init_aces       sta Aces,x
                dex
                bpl init_aces
                ; Normal game mode
                lda #GM_NORMAL
                sta GameMode
                ; Only mouse pointer sprites
                lda #%00000011
                sta VIC+21
                lda VIC+16
                and #%00000011
                sta VIC+16
                rts

