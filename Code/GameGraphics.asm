!zone GameGraphics
PressYesBtn     lda bYesBtnPressed
                bne +
                ldx #6
                lda #0
-               sta $d99e,x
                dex
                bpl -

                sta $d9c6
                sta $d9ee

                ldx #7
                lda #1
                sta bYesBtnPressed
-               sta $da16,x
                dex
                bpl -

                sta $d9a5
                sta $d9cd
                sta $d9f5
                
                lda #32
                sta $05c8
                inc $05c9
                inc $05ca
                inc $05cb
                inc $05f1
                inc $05f2
                inc $05f3
+               rts

ReleaseYesBtn   lda bYesBtnPressed
                beq +
                ldx #6
                lda #1
-               sta $d99e,x
                dex
                bpl -

                sta $d9c6
                sta $d9ee

                ldx #7
                lda #0
                sta bYesBtnPressed
-               sta $da16,x
                dex
                bpl -

                sta $d9a5
                sta $d9cd
                sta $d9f5

                lda #169
                sta $05c8
                dec $05c9
                dec $05ca
                dec $05cb
                dec $05f1
                dec $05f2
                dec $05f3
+               rts

PressNoBtn      lda bNoBtnPressed
                bne +
                ldx #6
                lda #0
-               sta $d9a6,x
                dex
                bpl -

                sta $d9ce
                sta $d9f6

                ldx #7
                lda #1
                sta bNoBtnPressed
-               sta $da1e,x
                dex
                bpl -

                sta $d9ad
                sta $d9d5
                sta $d9fd

                inc $05d1
                inc $05d2
                inc $05f9
                inc $05fa
+               rts

ReleaseNoBtn    lda bNoBtnPressed
                beq +
                ldx #6
                lda #1
-               sta $d9a6,x
                dex
                bpl -

                sta $d9ce
                sta $d9f6

                ldx #7
                lda #0
                sta bNoBtnPressed
-               sta $da1e,x
                dex
                bpl -

                sta $d9ad
                sta $d9d5
                sta $d9fd

                dec $05d1
                dec $05d2
                dec $05f9
                dec $05fa
+               rts

IsInYesBtn      lda #0
                sta res
                lda MouseInfo
                cmp #15
                bcc +
                cmp #21
                bcs +
-               lda MouseInfo+1
                cmp #11
                bcc +
                cmp #13
                bcs +
                lda #1
                sta res
+               rts

IsInNoBtn       lda #0
                sta res
                lda MouseInfo
                cmp #23
                bcc +
                cmp #29
                bcs +
                jmp -
+               rts

GetMenuItem     lda #3
                sta modulo
                ldx MouseInfo+1
                dex
                txa
                jsr Mod
                dex
                dex
                dex
                stx res
                rts

DlgSpriteHandler
                lda GameMode
                cmp #GM_DIALOG
                beq +
                rts
+               lda DialogMode
                cmp #DM_SHUTDOWN
                bne +
                ; In shutdown dlg
                lda #SP_tvGray
                sta SPRPTR_2
                lda #CL_MIDGRAY
                sta col2
                lda #SP_tvBlack
                sta SPRPTR_3
                lda #CL_BLACK
                sta col3
                lda #113
                sta yPos2
                sta yPos3
                lda #104
                sta xPos2
                sta xPos3
                lda #SP_VertLine
                sta SPRPTR_4
                sta SPRPTR_5
                lda #CL_WHITE
                sta col4
                lda #CL_BLACK
                sta col5
                lda #65
                sta xPos4
                lda #151
                sta yPos4
                lda #248
                sta xPos5
                lda #90
                sta yPos5
                rts
+               ; Load dialog
                lda #SP_DriveGray
                sta SPRPTR_2
                lda #CL_DARKGRAY
                sta col2
                lda #SP_DriveBlack
                sta SPRPTR_3
                lda #CL_BLACK
                sta col3
                lda #105
                sta yPos2
                sta yPos3
                lda #119
                sta xPos2
                sta xPos3
                lda #SP_VertLine
                sta SPRPTR_4
                sta SPRPTR_5
                lda #CL_WHITE
                sta col4
                lda #CL_BLACK
                sta col5
                lda #81
                sta xPos4
                lda #119
                sta yPos4
                lda #232
                sta xPos5
                lda #90
                sta yPos5
                rts

ShowLoadDlg     lda #GM_DIALOG
                sta GameMode
                lda #DM_LOAD
                sta DialogMode
                lda #19
                sta MapWidth
                lda #6
                sta MapHeight
                lda #<LoadDlgMap
                sta SMC_MapMemPos
                lda #>LoadDlgMap
                sta SMC_MapMemPos+1
                lda #$d2
                sta SMC_ScrMemPos
                lda #$04
                sta SMC_ScrMemPos+1
                lda #<Colors
                sta SMC_AttribsPos
                lda #>Colors
                sta SMC_AttribsPos+1
                jsr DrawMap
                rts

ShowShutDownDlg lda #GM_DIALOG
                sta GameMode
                lda #DM_SHUTDOWN
                sta DialogMode
                lda #23
                sta MapWidth
                lda #10
                sta MapHeight
                lda #<ShutDownDlgMap
                sta SMC_MapMemPos
                lda #>ShutDownDlgMap
                sta SMC_MapMemPos+1
                lda #$d0
                sta SMC_ScrMemPos
                lda #$04
                sta SMC_ScrMemPos+1
                lda #<Colors
                sta SMC_AttribsPos
                lda #>Colors
                sta SMC_AttribsPos+1
                jsr DrawMap
                rts

KillStartMenu   lda #47
                ldx #18
-               sta $0568,x
                sta $0590,x
                sta $05b8,x
                sta $05e0,x
                sta $0608,x
                sta $0630,x
                sta $0658,x
                sta $0680,x
                sta $06a8,x
                sta $06d0,x
                sta $06f8,x
                sta $0720,x
                sta $0748,x
                dex
                bpl -
                lda #CL_DARKBLUE
                ldx #18
--              sta $d968,x
                sta $d990,x
                sta $d9b8,x
                sta $d9e0,x
                sta $da08,x
                sta $da30,x
                sta $da58,x
                sta $da80,x
                sta $daa8,x
                sta $dad0,x
                sta $daf8,x
                sta $db20,x
                sta $db48,x
                dex
                bpl --
                rts

KillShutDownDlg lda #47
                ldx #23
-               sta $04d0,x
                sta $04f8,x
                sta $0520,x
                sta $0548,x
                sta $0570,x
                sta $0598,x
                sta $05c0,x
                sta $05e8,x
                sta $0610,x
                sta $0638,x
                dex
                bpl -
                lda #CL_DARKBLUE
                ldx #23
--              sta $d8d0,x
                sta $d8f8,x
                sta $d920,x
                sta $d948,x
                sta $d970,x
                sta $d998,x
                sta $d9c0,x
                sta $d9e8,x
                sta $da10,x
                sta $da38,x
                dex
                bpl --
                rts

; Is called at line 0 50/60 times per second
; Checks whether cursor pointer is in StartMenu
; If yes, it 
MenuItems       !byte 112,136,160,185
HL_Offsets      !byte 3,16,17,43,56,57,83,96,97,123,136,137
Ycoords         !byte 10,13,16,19

Highlight       jsr IsInBarBox
                lda res
                bne +
                jsr CleanUp
                lda #$ff
                sta MenuItem
                rts
+               ; Get MenuItem number (0,1,2,3) in X
                lda #3
                sta modulo
                ldx MouseInfo+1
                dex
                txa
                jsr Mod
                dex
                dex
                dex

                ; Sprites
                lda #SP_Balken
                sta SPRPTR_6
                sta SPRPTR_7
                lda #CL_DARKBLUE
                sta col6
                sta col7
                lda MenuItems,x
                sta yPos6
                sta yPos7
                lda #56
                sta xPos6
                lda #104
                sta xPos7
                lda #%11000000
                sta VIC+27; behind chars
                sta VIC+23; stretch vert
                sta VIC+29; stretch horz

                ; Characters
                cpx MenuItem
                bne +
                rts
+               jsr CleanUp
                ldx MenuItem
                lda Ycoords,x
                tay
                lda ScrTabLo,y
                sta $fb
                lda ScrTabHi,y
                sta $fc
                
                ; Fill with blue and white
                lda #CL_WHITE
                jsr ChangeItemColor

                cpx #3
                bcs +
                ; For menu items 0,1,2
                ldx #8
-               lda HL_Offsets,x
                tay
                lda #47
                sta ($fb),y
                dex
                bpl -
                rts
+               ; For menu item 3
                ldx #2
-               lda HL_Offsets,x
                tay
                lda #111
                sta ($fb),y
                dex
                bpl -
                ldx #3
-               lda HL_Offsets,x
                tay
                lda #47
                sta ($fb),y
                inx
                cpx #9
                bcc -
                lda #112
                ldy #123
                sta ($fb),y
                lda #113
                ldy #136
                sta ($fb),y
                iny
                sta ($fb),y
                rts

CleanUp         ; Here, X is the new menu item
                txa
                ldx MenuItem; old one (that's supposed to be cleaned up for)
                sta MenuItem

                cpx #4
                bcc +
                rts
+               lda Ycoords,x
                tay
                lda ScrTabLo,y
                sta $fb
                lda ScrTabHi,y
                sta $fc

                lda #CL_BLACK
                jsr ChangeItemColor

                cpx #3
                bcs +
                ; For menu items 0,1,2
                ldx #8
-               lda HL_Offsets,x
                tay
                lda #32
                sta ($fb),y
                dex
                bpl -
                rts
+               ; For menu item 3
                ldx #2
-               lda HL_Offsets,x
                tay
                lda #45
                sta ($fb),y
                dex
                bpl -
                ldx #3
-               lda HL_Offsets,x
                tay
                lda #32
                sta ($fb),y
                inx
                cpx #9
                bcc -
                lda #31
                ldy #123
                sta ($fb),y
                lda #30
                ldy #136
                sta ($fb),y
                iny
                sta ($fb),y
                rts

; Changes the item's text color to A
; Needs:
; * A (color) and X (menu item) to be set
; * FBFC: item's scr mem location
color           !byte 0
ChangeItemColor sta color
                ; Get item's color mem location in FDFE
                lda $fb
                sta $fd
                lda $fc
                clc
                adc #$d4
                sta $fe
                ; At the right place (add 8 to it)
                lda $fd
                clc
                adc #8
                sta $fd
                lda $fe
                adc #0
                sta $fe

                cpx #3
                bcs +
                ; For menu items 0,1,2
                txa
                pha
                ldx #2
--              ldy #7
                lda color
-               sta ($fd),y
                dey
                bpl -
                ldy #40
                jsr AddYtoFDFE
                dex
                bpl --
                
                pla
                tax
                rts
+               ; For menu item 3
                ldy #40
                jsr AddYtoFDFE
                ldy #7
                lda color
-               sta ($fd),y
                dey
                bpl -
                ldy #40
                jsr AddYtoFDFE
                ldy #7
                lda color
-               sta ($fd),y
                dey
                bpl -
                rts

DrawSolitaire   lda #SP_SolitaireBlack
                sta SPRPTR_4
                lda #CL_BLACK
                sta col4
                lda #132
                sta yPos4
                sta yPos5
                lda #57
                sta xPos4
                sta xPos5
                lda #SP_SolitaireRed
                sta SPRPTR_5
                lda #CL_RED
                sta col5
                rts

DrawKing        lda #SP_KingBlack
                sta SPRPTR_4
                lda #CL_BLACK
                sta col4
                lda #156
                sta yPos4
                sta yPos5
                lda #55
                sta xPos4
                sta xPos5
                lda #SP_KingWhite
                sta SPRPTR_5
                lda #CL_ROSE
                sta col5
                rts

DrawMine        lda #SP_MineBlack
                sta SPRPTR_4
                lda #CL_BLACK
                sta col4
                lda #180
                sta yPos4
                sta yPos5
                lda #57
                sta xPos4
                sta xPos5
                lda #SP_MineWhite
                sta SPRPTR_5
                lda #CL_WHITE
                sta col5
                rts

Draw_TV         lda #SP_tvGray
                sta SPRPTR_4
                lda #CL_MIDGRAY
                sta col4
                lda #206
                sta yPos4
                sta yPos5
                lda #56
                sta xPos4
                sta xPos5
                lda #SP_tvBlack
                sta SPRPTR_5
                lda #CL_BLACK
                sta col5
                rts

Draw_W          lda #SP_W
                sta SPRPTR_2
                lda #204
                sta yPos2
                rts

Draw_ind        lda #SP_ind
                sta SPRPTR_3
                lda #182
                sta yPos3
                rts

Draw_do         lda #SP_do
                sta SPRPTR_2
                lda #161
                sta yPos2
                rts

Draw_ws         lda #SP_ws
                sta SPRPTR_3
                lda #140
                sta yPos3
                rts

Draw_s          lda #SP_s
                sta SPRPTR_2
                lda #119
                sta yPos2
                rts
                
IsInStartMenu   lda #0
                sta res
                jsr MouseToScr
                lda MouseInfo
                cmp #18
                bcs +
                lda MouseInfo+1
                cmp #10
                bcc +
                cmp #22
                bcs +
                lda #1
                sta res
+               rts

IsInBarBox      lda #0
                sta res
                jsr MouseToScr
                lda MouseInfo
                cmp #18
                bcs +
                cmp #3
                bcc +
                lda MouseInfo+1
                cmp #10
                bcc +
                cmp #22
                bcs +
                lda #1
                sta res
+               rts

IsInStartBtn    lda #0
                sta res
                lda MouseInfo+4
                bne +
                lda MouseInfo+2
                cmp #80
                bcs +
                cmp #26
                bcc +
                lda MouseInfo+3
                cmp #230
                bcc +
                cmp #249
                bcs +
                lda #1
                sta res
+               rts

DrawTaskbar     lda #40
                sta MapWidth
                lda #3
                sta MapHeight
                lda #<TaskbarMap
                sta SMC_MapMemPos
                lda #>TaskbarMap
                sta SMC_MapMemPos+1
                lda #$70
                sta SMC_ScrMemPos
                lda #$07
                sta SMC_ScrMemPos+1
                jsr DrawMap
                rts

; Only the raster IRQ writes taskbar sprites. The earlier Y pass also lets
; the menu sprites finish their current DMA before the pointers are changed.
PrepareTaskbarSpriteY
                lda StartBtnPushed
                sta TaskbarButtonState
                beq TaskbarSpriteYUp
                lda #248
                sta yPos2
                lda #231
                sta yPos3
                sta yPos4
                lda #233
                bne TaskbarFlagY
TaskbarSpriteYUp
                lda #230
                sta yPos2
                sta yPos3
                sta yPos4
                lda #232
TaskbarFlagY    sta yPos5
                sta yPos7
                lda #231
                sta yPos6
                ; Sprite 3 finished its menu icon long ago. Sprite 4's last
                ; visible TV pixels are at 225; its remaining rows are blank.
                lda #SP_VertLine
                sta SPRPTR_3
                lda #3
                sta xPos3
                lda TaskbarButtonState
                eor #1
                sta col3
-               lda $d012
                cmp #226
                bcc -
                lda #SP_VertLine
                sta SPRPTR_4
                lda #56
                sta xPos4
                lda TaskbarButtonState
                sta col4
                ; Keep the blue gap at 228; switch before the menu edge at 230.
                ; Continue directly into sprite setup, without another IRQ
                ; entry whose timing would depend on the cursor's DMA.
-               lda $d012
                cmp #229
                bcc -
                lda #CL_BLACK
                sta MULTICOLOR1
                rts
TaskbarButtonState !byte 0

DrawSpritesUp   lda #0
                sta VIC+23
                sta VIC+27
                sta VIC+29
                lda #SP_ClockMaskBlueUp
                jsr PrepareClockMaskSprite
                lda #SP_L
                sta SPRPTR_2
                lda #CL_MIDGRAY
                sta col2
                lda #55
                sta xPos2

                lda #SP_WinFlag
                sta SPRPTR_5
                lda #CL_BLACK
                sta col5
                lda #30
                sta xPos5

                lda #SP_FlagPart
                sta SPRPTR_7
                lda #CL_RED
                sta col7
                lda #30
                sta xPos7

                lda #%11111111
                sta VIC+21
                lda #0
                sta VIC+27; behind chars
                sta VIC+23; stretch vert
                rts

DrawButtonDown  lda #19
                sta MapWidth
                lda #3
                sta MapHeight
                lda #<StartBtnDownMap
                sta SMC_MapMemPos
                lda #>StartBtnDownMap
                sta SMC_MapMemPos+1
                lda #$70
                sta SMC_ScrMemPos
                lda #$07
                sta SMC_ScrMemPos+1
                jsr DrawMap
                ; Also the Start menu
                lda #19
                sta MapWidth
                lda #13
                sta MapHeight
                lda #<StartMenuMap
                sta SMC_MapMemPos
                lda #>StartMenuMap
                sta SMC_MapMemPos+1
                lda ScrTabLo+9
                sta SMC_ScrMemPos
                lda ScrTabHi+9
                sta SMC_ScrMemPos+1
                jsr DrawMap
                rts

DrawSpritesDown lda #0
                sta VIC+23
                sta VIC+27
                lda #%00000100
                sta VIC+29
                lda #SP_ClockMaskBlueDown
                jsr PrepareClockMaskSprite
                lda #SP_HorzLine
                sta SPRPTR_2
                lda #CL_WHITE
                sta col2
                lda #48
                sta xPos2

                lda #SP_WinFlag
                sta SPRPTR_5
                lda #CL_BLACK
                sta col5
                lda #31
                sta xPos5

                lda #SP_FlagPart
                sta SPRPTR_7
                lda #CL_RED
                sta col7
                lda #31
                sta xPos7

                lda #%11111111
                sta VIC+21
                lda #0
                sta VIC+27; behind chars
                sta VIC+23; stretch vert
                rts

; Sprite 6 masks the extra multicolor edge pixels at raster 232-234.
; Its transparent middle rows leave time to restore the blue flag after 234.
; The two patterns keep the flag's original position in both button states.
PrepareClockMaskSprite
                sta SPRPTR_6
                lda #CL_LIGHTGRAY
                sta col6
                lda #39; X=295, expanded pixels at 295-296 and 339-340
                sta xPos6
                lda xposmsb
                ora #%01000000
                sta xposmsb
                lda VIC+29
                ora #%01000000
                sta VIC+29
                rts

RestoreBlueFlagSprite
                lda VIC+29
                and #%10111111
                sta VIC+29
                lda xposmsb
                and #%10111111
                sta xposmsb
                lda TaskbarButtonState
                beq ClockBlueFlagUp
                lda #31
                bne ClockBlueFlagX
ClockBlueFlagUp lda #30
ClockBlueFlagX  sta xPos6
                lda #CL_LIGHTBLUE
                sta col6
                rts

; The blue flag ends at 244. The same sprite supplies the white pixels joining
; the clock's black left edge to its white bottom edge at raster 249.
DrawClockCornerSprite
                lda #38; X=294, two unexpanded pixels cover the full corner
                sta xPos6
                lda xposmsb
                ora #%01000000
                sta xposmsb
                lda #CL_WHITE
                sta col6
                rts

