!zone GeneralDialogRoutines
; Is invoked when mouse button is released
; Returns 1 iff Ok button was pressed
ReactOptsDlg    lda #0
                sta res
                ; Is mouse in relevant area
                ldx Rect
                ldy Rect+1
                cpx #11
                bcc +
                cpx #28
                bcs +
                cpy #6
                bcc +
                cpy #23
                bcs +
                jmp ++
+               rts

++              jsr IsInOptsDlgBtn; res is filled here
                lda res
                beq +
                rts
                
+               ; NOT clicked in button
                cpy #9
                bcc InPatternArea
                cpy #10
                beq InColorArea
                cpy #15
                bcc +
                cpy #18
                bcc InMiscArea
+               rts

InMiscArea      cpx #13
                bcs +
                rts
+               cpx #23
                bcc +
                rts
+               cpy #15
                beq SoundOn
                ; Timer On/Off option pressed
                lda Stats_WithTimer
                and #%00000001
                eor #%00000001
                sta Stats_WithTimer
                lda #155
                clc
                adc Stats_WithTimer
                sta SCRMEM+693
                rts
SoundOn         lda Stats_SoundOn
                and #%00000001
                eor #%00000001
                sta Stats_SoundOn
                lda #155
                clc
                adc Stats_SoundOn
                sta SCRMEM+613
                rts

InPatternArea   jsr ChoosePattern
                rts
                
InColorArea     lda Stats_CardColor
                and #%00001111
                cpx #19
                beq decCol
                cpx #25
                beq incCol
                rts
decCol          tax
                dex
                cpx #1
                bne +
                dex
+               stx Stats_CardColor
                jmp change_color
incCol          tax
                inx
                cpx #1
                bne +
                inx
+               stx Stats_CardColor
change_color    ; Change color visually
                lda Stats_CardColor
                sta $d9a5
                sta $d9a6
                sta $d9a7
                sta $d925
                sta $d926
                sta $d927
                sta $d92a
                sta $d92b
                sta $d92c
                sta $d92f
                sta $d930
                sta $d931
                rts

ChoosePattern   ; Makem all green
                lda #<($d800+252); d8fc
                sta $fd
                lda #>($d800+252)
                sta $fe
                ldy #14
                lda #CL_DARKGREEN
-               sta ($fd),y
                dey
                bpl -
                ldy #40
                jsr AddYtoFDFE
                lda #CL_DARKGREEN
                ldy #0
                sta ($fd),y
                ldy #4
                sta ($fd),y
                iny
                sta ($fd),y
                ldy #9
                sta ($fd),y
                iny
                sta ($fd),y
                ldy #14
                sta ($fd),y
                ldy #40
                jsr AddYtoFDFE
                ldy #14
                lda #CL_DARKGREEN
-               sta ($fd),y
                dey
                bpl -
                ; Select
                lda #5
                sta modulo
                txa
                sec
                sbc #12
                jsr Mod
                stx Stats_Pattern
                jsr SelectPattern
                rts
                

SetColor        lda Stats_CardColor
                ldx #166
-               sta Colors,x
                inx
                cpx #172
                bcc -
                ;sta Colors+255
                rts


SetOptions      jsr SetColor
                ; Redraw piles if color or pattern has changed
                cmp prev_cardcolor
                bne RedrawAll
                lda Stats_Pattern
                cmp prev_pattern
                bne RedrawAll
                rts; no change (maybe only sound)
RedrawAll       jsr DrawPiles
                jsr DrawPanel
                rts

prev_cardcolor  !byte 0
prev_pattern    !byte 0
ShowOptionsDlg  lda Stats_CardColor
                sta prev_cardcolor
                lda Stats_Pattern
                sta prev_pattern
                
                jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_OPTIONS
                sta DialogMode
                lda #<OptionsDlgMap
                sta $fb
                lda #>OptionsDlgMap
                sta $fc
                lda #19
                sta MapWidth
                lda #22
                sta MapHeight
                ldy #10
                ldx #2
                jsr PosToScrMem
                jsr DrawMap
                ; Fill in information
                lda Stats_SoundOn
                clc
                adc #155
                sta SCRMEM+613
                lda Stats_WithTimer
                clc
                adc #155
                sta SCRMEM+693
                ; Fill color
                lda Stats_CardColor
                sta $d9a5
                sta $d9a6
                sta $d9a7
                ; Select pattern
SelectPattern   ldx Stats_Pattern
                lda Mult5,x
                clc
                adc #12
                tay
                ldx #6
                jsr PosToScrMem
                lda $fe
                clc
                adc #($d8 - >SCRMEM)
                sta $fe
                ldy #4
                lda #CL_DARKBLUE
-               sta ($fd),y
                dey
                bpl -
                ldy #40
                jsr AddYtoFDFE
                lda #CL_DARKBLUE
                ldy #0
                sta ($fd),y
                ldy #4
                sta ($fd),y
                ldy #40
                jsr AddYtoFDFE
                ldy #4
                lda #CL_DARKBLUE
-               sta ($fd),y
                dey
                bpl -
                rts
                

ShowStatsDlg    jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_STATS
                sta DialogMode
                lda #<Stats_DlgMap
                sta $fb
                lda #>Stats_DlgMap
                sta $fc
                ; Fill in the data
                ; Wins
                lda Stats_Wins
                and #$0f; low (decimal) digit
                clc
                adc #48
                ldy #81
                sta ($fb),y
                dey
                lda Stats_Wins
                lsr
                lsr
                lsr
                lsr; high decimal digit
                clc
                adc #48
                sta ($fb),y
                dey
                lda Stats_Wins+1
                and #$0f; low decimal digit
                beq +
                clc
                adc #48
                sta ($fb),y                
+               ; Lost
                lda Stats_Lost
                and #$0f; low (decimal) digit
                clc
                adc #48
                ldy #99
                sta ($fb),y
                dey
                lda Stats_Lost
                lsr
                lsr
                lsr
                lsr; high decimal digit
                clc
                adc #48
                sta ($fb),y
                dey
                lda Stats_Lost+1
                and #$0f; low decimal digit
                beq +
                clc
                adc #48
                sta ($fb),y
                ;; Wins
                ;lda Stats_Wins
                ;jsr ByteToDeciChar
                ;lda DigitHi
                ;ldy #80
                ;sta ($fb),y
                ;lda DigitLo
                ;iny
                ;sta ($fb),y
                ;; Lost
                ;lda Stats_Lost
                ;jsr ByteToDeciChar
                ;lda DigitHi
                ;ldy #98
                ;sta ($fb),y
                ;lda DigitLo
                ;iny
                ;sta ($fb),y
+               ; Best time
                lda Stats_Time0+1
                jsr ByteToDeciChar
                lda DigitHi
                ldy #150
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                lda Stats_Time0
                jsr ByteToDeciChar
                lda DigitHi
                ldy #153
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                ; Second best time
                lda Stats_Time1+1
                jsr ByteToDeciChar
                lda DigitHi
                ldy #168
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                lda Stats_Time1
                jsr ByteToDeciChar
                lda DigitHi
                ldy #171
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                ; Third best time
                lda Stats_Time2+1
                jsr ByteToDeciChar
                lda DigitHi
                ldy #186
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                lda Stats_Time2
                jsr ByteToDeciChar
                lda DigitHi
                ldy #189
                sta ($fb),y
                lda DigitLo
                iny
                sta ($fb),y
                ;----------------
                lda #18
                sta MapWidth
                lda #13
                sta MapHeight
                ldy #11
                ldx #6
                jsr PosToScrMem
                jsr DrawMap
                rts
                
ShowRUSureDlg   jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #<RUSure_DlgMap
                sta $fb
                lda #>RUSure_DlgMap
                sta $fc
                lda #18
                sta MapWidth
                lda #10
                sta MapHeight
                ldy #11
                ldx #7
                jsr PosToScrMem
                jsr DrawMap
                rts
                
ShowAboutDlg    jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_ABOUT
                sta DialogMode
                lda #<About_DlgMap
                sta $fb
                lda #>About_DlgMap
                sta $fc
                lda #20
                sta MapWidth
                lda #11
                sta MapHeight
                ldy #10
                ldx #6
                jsr PosToScrMem
                jsr DrawMap
                rts
                
ShowInstrDlg    lda #%00000011
                sta VIC+21
                jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_INSTRUCTS
                sta DialogMode
                lda #<Instr_DlgMap
                sta $fb
                lda #>Instr_DlgMap
                sta $fc
                lda #38
                sta MapWidth
                lda #22
                sta MapHeight
                ldy #1
                ldx #2
                jsr PosToScrMem
                jsr DrawMap
                rts

ShowWonDlg      jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_WON
                sta DialogMode
                lda #<Won_DlgMap
                sta $fb
                lda #>Won_DlgMap
                sta $fc
                lda #19
                sta MapWidth
                lda #11
                sta MapHeight
                ldy #10
                ldx #7
                jsr PosToScrMem
                jsr DrawMap
                rts

YesNoBtnsRect   !byte 168,248,159,174
StatsDlgBtnRect !byte 208,240,127,142
InstDlgBtnRect  !byte 120,248,215,230
AboutDlgBtnRect !byte 224,255,159,174
OptsDlgBtnRect  !byte 203,245,215,229
WonDlgBtnsRect  !byte 168,248,167,181

; BtnRect in sprite coords (with VIC+16 = 0): xfrom, xto, yfrom, yto
; Requires pointer to struct in FB
IsInBtnRect     tya
                pha
                lda VIC+16
                and #%00000001
                bne not_in_btn
                lda VIC
                ldy #0
                cmp ($fb),y
                bcc not_in_btn
                iny
                cmp ($fb),y
                bcs not_in_btn
                lda VIC+1
                iny
                cmp ($fb),y
                bcc not_in_btn
                iny
                cmp ($fb),y
                bcs not_in_btn
                lda #1
                sta res
                jmp +
                rts
not_in_btn      lda #0
                sta res
+               pla
                tay
                rts

IsInYesNoBtns   lda #<YesNoBtnsRect
                sta $fb
                lda #>YesNoBtnsRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInStatsDlgBtn lda #<StatsDlgBtnRect
                sta $fb
                lda #>StatsDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInInstDlgBtn  lda #<InstDlgBtnRect
                sta $fb
                lda #>InstDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInAboutDlgBtn lda #<AboutDlgBtnRect
                sta $fb
                lda #>AboutDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInOptsDlgBtn  lda #<OptsDlgBtnRect
                sta $fb
                lda #>OptsDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInWonDlgBtns  lda #<WonDlgBtnsRect
                sta $fb
                lda #>WonDlgBtnsRect
                sta $fc
                jsr IsInBtnRect
                rts

PressRelease    ldx #123
                ldy #142
                jsr SwapChars
                ldx #143
                ldy #159
                jsr SwapChars
                ldx #122
                ldy #158
                jsr SwapChars
                ldx #118
                ldy #214
                jsr SwapChars
                ldx #120
                ldy #215
                jsr SwapChars
                ldx #245
                ldy #216
                jsr SwapChars
                ldx #246
                ldy #217
                jsr SwapChars
                ldx #247
                ldy #218
                jsr SwapChars
                ldx #242
                ldy #187
                jsr SwapChars
                rts

PressOk         lda #1
                sta bButtonPressing
                jmp PressReleaseOk

ReleaseOk       lda #0
                sta bButtonPressing
                jmp PressReleaseOk

PressReleaseOk  lda $d012
                cmp #255
                bne PressReleaseOk
                ldx #99
                ldy #130
                jsr SwapChars
                ldx #100
                ldy #131
                jsr SwapChars
                jmp PressRelease

PressYes        lda #1
                sta bButtonPressing
                sta bIsYes
                jmp PressReleaseYes

ReleaseYes      lda #0
                sta bButtonPressing
                jmp PressReleaseYes

PressReleaseYes lda $d012
                cmp #255
                bne PressReleaseYes
                ldx #101
                ldy #134
                jsr SwapChars
                ldx #102
                ldy #135
                jsr SwapChars
                ldx #103
                ldy #136
                jsr SwapChars
                jmp PressRelease

PressNo         lda #1
                sta bButtonPressing
                lda #0
                sta bIsYes
                jmp PressReleaseNo

ReleaseNo       lda #0
                sta bButtonPressing
                jmp PressReleaseNo

PressReleaseNo  lda $d012
                cmp #255
                bne PressReleaseNo
                ldx #104
                ldy #137
                jsr SwapChars
                ldx #105
                ldy #138
                jsr SwapChars
                ldx #132
                ldy #142
                jsr SwapChars
                ldx #139
                ldy #159
                jsr SwapChars
                ldx #172
                ldy #158
                jsr SwapChars
                ldx #224
                ldy #214
                jsr SwapChars
                ldx #255
                ldy #215
                jsr SwapChars
                rts

Pause           ldx #32
                lda #0
                sta dummy
-               dec dummy
                bne -
                dex
                bne -
                rts

; Expects indices in X and Y
SwapChars       ;Prepare char addrs in FBFC and FDFE
                lda #0
                sta $fc
                sta $fe
                
                stx $fb
                asl $fb
                rol $fc
                asl $fb
                rol $fc
                asl $fb
                rol $fc
                lda $fc
                clc
                adc #>GAME_CHARSET
                sta $fc
                
                sty $fd
                asl $fd
                rol $fe
                asl $fd
                rol $fe
                asl $fd
                rol $fe
                lda $fe
                clc
                adc #>GAME_CHARSET
                sta $fe
                
                ldy #7
-               lda ($fb),y
                sta dummy
                lda ($fd),y
                sta ($fb),y
                lda dummy
                sta ($fd),y
                dey
                bpl -
                rts
                
