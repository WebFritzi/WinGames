!zone GeneralDialogRoutines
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

ShowThanksDlg   jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_THANKS
                sta DialogMode
                lda #<Thanks_DlgMap
                sta $fb
                lda #>Thanks_DlgMap
                sta $fc
                lda #20
                sta MapWidth
                lda #10
                sta MapHeight
                ldy #10
                ldx #7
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
                lda #23
                sta MapHeight
                ldy #1
                ldx #1
                jsr PosToScrMem
                jsr DrawMap
                rts

; Expects no of transferable cards in A
ShowTMCDlg      jsr ByteToDeciChar
                jsr SaveScreen
                lda #GM_DIALOG
                sta GameMode
                lda #DM_TOOMANYCARDS
                sta DialogMode
                lda #<TMC_DlgMap
                sta $fb
                lda #>TMC_DlgMap
                sta $fc
                lda #20
                sta MapWidth
                lda #11
                sta MapHeight
                ldy #10
                ldx #6
                jsr PosToScrMem
                jsr DrawMap
                ; Fill in digits
                ldy #11
                ldx #12
                jsr PosToScrMem
                ldy #0
                lda DigitHi
                sta ($fd),y
                iny
                lda DigitLo
                sta ($fd),y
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
                lda #12
                sta MapHeight
                ldy #10
                ldx #6
                jsr PosToScrMem
                jsr DrawMap
                rts

StatsDlgBtnRect !byte 208,240,127,142
YesNoBtnsRect   !byte 168,248,159,174
InstDlgBtnRect  !byte 120,248,215,230
TMCDlgBtnRect   !byte 224,255,159,174; = AboutRect = ThanksRect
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

IsInStatsDlgBtn lda #<StatsDlgBtnRect
                sta $fb
                lda #>StatsDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInYesNoBtns   lda #<YesNoBtnsRect
                sta $fb
                lda #>YesNoBtnsRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInInstDlgBtn  lda #<InstDlgBtnRect
                sta $fb
                lda #>InstDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInTMCDlgBtn   lda #<TMCDlgBtnRect
                sta $fb
                lda #>TMCDlgBtnRect
                sta $fc
                jsr IsInBtnRect
                rts

IsInWonDlgBtns  lda #<WonDlgBtnsRect
                sta $fb
                lda #>WonDlgBtnsRect
                sta $fc
                jsr IsInBtnRect
                rts

PressOk         lda #1
                sta bButtonPressing
                jmp PressReleaseOk

ReleaseOk       lda #0
                sta bButtonPressing
PressReleaseOk  lda $d012
                cmp #255
                bne PressReleaseOk
                ldx #99
                ldy #228
                jsr SwapChars
                ldx #100
                ldy #229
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
                ldy #230
                jsr SwapChars
                ldx #102
                ldy #231
                jsr SwapChars
                ldx #103
                ldy #232
                jsr SwapChars
PressRelease    ldx #123
                ldy #235
                jsr SwapChars
                ldx #224
                ldy #236
                jsr SwapChars
                ldx #122
                ldy #237
                jsr SwapChars
                ldx #118
                ldy #238
                jsr SwapChars
                ldx #120
                ldy #239
                jsr SwapChars
                rts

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
                ldy #233
                jsr SwapChars
                ldx #105
                ldy #234
                jsr SwapChars
                ldx #246
                ldy #241
                jsr SwapChars
                ldx #240
                ldy #242
                jsr SwapChars
                ldx #247
                ldy #243
                jsr SwapChars
                ldx #248
                ldy #244
                jsr SwapChars
                ldx #249
                ldy #245
                jsr SwapChars
                rts

Pause2          ldx #32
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

