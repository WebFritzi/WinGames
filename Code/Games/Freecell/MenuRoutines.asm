!zone MenuRoutines
;Expects menu item index in SelMenuItem
HM_SelMenuItem  ;obtain selected menu index
                lda VIC+1
                sec
                sbc #62
                lsr
                lsr
                lsr
                lsr
                cmp SelMenuIndex
                bne highlight1
                rts
                ;highlight
highlight1      sta SelMenuIndex
                ;------------------X
                lda #76
                sta VIC+8
                lda #124
                sta VIC+10
                ;------------------Y
                lda SelMenuIndex
                asl
                asl
                asl
                asl
                clc
                adc #62
                sta VIC+9
                sta VIC+11
                ;------------------
                lda #%00111111
                sta VIC+21
                
                ;sel item->white, others->black
                jsr DrawHelpMenuMap
                ldy #87
                jsr SelectText
                
                rts

;Expects menu item index in SelMenuItem
GM_SelMenuItem  ;;obtain selected menu index
                lda VIC+1
                sec
                sbc #62
                lsr
                lsr
                lsr
                lsr
                cmp SelMenuIndex
                bne highlight
                rts
                ;highlight
highlight       sta SelMenuIndex
                ;------------------X
                lda #28
                sta VIC+8
                lda #68
                sta VIC+10
                ;------------------Y
                lda SelMenuIndex
                asl
                asl
                asl
                asl
                clc
                adc #62
                sta VIC+9
                sta VIC+11
                ;------------------
                lda #%00111111
                sta VIC+21
                
                ;sel item->white, others->black
                jsr DrawGameMenuMap
                ldy #81
                jsr SelectText
                rts

;Expects ... in Y
SelectText      lda #$0
                sta $fb
                lda #$d8
                sta $fc
                jsr AddYtoFBFC
                
                tya
                sec
                sbc #81
                lsr
                lsr
                clc
                adc #10
                sta dummy
                
                lda SelMenuIndex
                asl
                asl
                clc
                adc SelMenuIndex
                asl
                asl
                asl
                asl
                tay
                ldx #0
                jsr AddYXtoFBFC

                lda #CL_WHITE
                ldy dummy; (10 if GM, 11 if HM)
                dey
white_it        sta ($fb),y
                dey
                bpl white_it
                rts

IsInGameMenu    lda #1
                sta res
                lda VIC+16
                bne no_gm
                lda VIC
                cmp #28
                bcc no_gm
                cmp #116
                bcs no_gm
                lda VIC+1
                cmp #62
                bcc no_gm
                cmp #126
                bcs no_gm
                rts
no_gm           lda #0
                sta res
                rts
                
IsInHelpMenu    lda #1
                sta res
                lda VIC+16
                bne no_hm
                lda VIC
                cmp #76
                bcc no_hm
                cmp #164
                bcs no_hm
                lda VIC+1
                cmp #62
                bcc no_hm
                cmp #94
                bcs no_hm
                rts
no_hm           lda #0
                sta res
                rts

ShowGameMenu    lda #GM_MENU
                sta GameMode
                lda #MM_GAME
                sta MenuMode
                lda #255
                sta SelMenuIndex
                jsr SaveScreen
                ldx #5
invert_game     lda SCRMEM,x
                clc
                adc #128
                sta SCRMEM,x
                dex
                bpl invert_game
DrawGameMenuMap lda #<GameMenuMap
                sta $fb
                lda #>GameMenuMap
                sta $fc
                ; Show with Undo or Redo
                lda MayUndo
                bne showUndo
                ; else: show Redo
                ldy #37
                lda #82; R
                sta ($fb),y
                iny
                lda #5;  e
                sta ($fb),y
                jmp drawGM_Map
showUndo        ldy #37
                lda #85; U
                sta ($fb),y
                iny
                lda #14;  n
                sta ($fb),y
drawGM_Map      lda #12
                sta MapWidth
                lda #9
                sta MapHeight
                lda #<(SCRMEM+$28)
                sta $fd
                lda #>(SCRMEM+$28)
                sta $fe
                jsr DrawMap
                rts
                
ShowHelpMenu    lda #GM_MENU
                sta GameMode
                lda #MM_HELP
                sta MenuMode
                lda #255
                sta SelMenuIndex
                jsr SaveScreen
                ldx #6
invert_help     lda SCRMEM,x
                clc
                adc #128
                sta SCRMEM,x
                inx
                cpx #12
                bne invert_help
DrawHelpMenuMap lda #<HelpMenuMap
                sta $fb
                lda #>HelpMenuMap
                sta $fc
                lda #13
                sta MapWidth
                lda #5
                sta MapHeight
                lda #<(SCRMEM+$2e)
                sta $fd
                lda #>(SCRMEM+$2e)
                sta $fe
                jsr DrawMap
                rts
                
