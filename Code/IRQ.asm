!zone IRQ
RasterIRQ       lda $d019
                sta $d019
                
                lda $d012
                cmp #224
                bcc +++
                cmp #234
                bcc L_224
                cmp #244
                bcs L_244
; Enter before the badline at 235, then let the last mask row finish.
-               lda $d012
                cmp #235
                bcc -
                jsr RestoreBlueFlagSprite
                lda #CL_YELLOW
                sta MULTICOLOR1
                lda #244
                sta $d012
                jsr PrepareClockLowerRow
                jmp $ea81
L_244           jsr EnableClockLowerRow
-               lda $d012
                cmp #245
                bcc -
                jsr DrawClockCornerSprite
                lda #0
                sta $d012
                lda $d011
                and #%01111111
                sta $d011
                jmp $ea81
L_224           ; Prepare borders, palette and taskbar in one interrupt.
                lda #234
                sta $d012
                jsr PrepareTaskbarSpriteY
                lda TaskbarButtonState
                beq +
                jsr DrawSpritesDown
                jmp $ea81
+               jsr DrawSpritesUp
                jmp $ea81

+++             ; Y < 224
                cmp #106
                bcc L_0
                cmp #115
                bcc L_106
                cmp #151
                bcc L_115
                cmp #175
                bcc L_152
                cmp #200
                bcc L_175
                cmp #220
                bcc L_200
                
;L_220          ; Y = 220
                ; Only triggers in Dialog Mode
                ;inc $d020
                jsr MultiColorOn
                lda #224
                sta $d012
                ;dec $d020
                jmp $ea81
L_200           ; Y = 200
                ;lda $d012
;-               cmp $d012
;                beq -
;                inc $d020
                jsr Draw_W
                jsr Draw_TV
                ;dec $d020
                lda #224
                sta $d012
                jmp $ea81
L_175           ; Y = 175
                ;lda $d012
;-               cmp $d012
;                beq -
;                inc $d020
                jsr Draw_ind
                jsr DrawMine
                ;dec $d020
                lda #200
                sta $d012
                jmp $ea81
L_152           ; Y = 152
                ;lda $d012
;-               cmp $d012
;                beq -
;                inc $d020
                jsr Draw_do
                jsr DrawKing
                ;dec $d020
                lda #175
                sta $d012
                jmp $ea81
L_115           ; Y = 115
                ;inc $d020
                jsr Draw_s
                jsr Draw_ws
                jsr DrawSolitaire
                lda #152
                sta $d012
                ;dec $d020
                jmp $ea81
L_106           ; Y = 106
                ; Only triggers in Dialog Mode
                lda #CL_LIGHTGRAY
                sta BKGCOLOR
                lda #220
                sta $d012
                jmp $ea81
L_0             ; Y = 0
                jsr RestoreClockRaster
                lda xposmsb
                and #%10111111; sprite 6 leaves the clock before menu reuse
                sta xposmsb
                lda #CL_DARKBLUE
                sta MULTICOLOR1
                lda StartBtnPushed
                bne ++
                lda GameMode
                cmp #GM_DIALOG
                bne +
                ; No menu, but a dialog
                jsr MultiColorOff
                lda #CL_DARKBLUE
                sta BKGCOLOR
                jsr DlgSpriteHandler
                lda #106
                sta $d012
                jmp MouseJoy
+               ; no menu, no dialog
                lda #224
                sta $d012
                jmp MouseJoy
++              ; StartMenu open
                jsr MultiColorOn
                lda #31
                sta xPos2
                sta xPos3
                lda #CL_LIGHTGRAY
                sta col2
                sta col3
                lda #0
                sta VIC+29
                jsr Highlight
                lda #115
                sta $d012
                ; Mouse and Joystick
MouseJoy        jsr Joystick; port 2 updates the shared mouse coordinates
                jsr Mouse; port 1, then clamp and display the pointer
                jmp std_irq

InstallIRQ      sei
                jsr RestoreClockRaster
                ; SetGlobals selected port 1 before drawing the screen, so
                ; the SID has had time to finish its first POT conversion.
                lda potx
                sta oldpotx+1
                lda poty
                sta oldpoty+1
                lda #<RasterIRQ
                sta $0314
                lda #>RasterIRQ
                sta $0315
                ; Raster IRQ at y=0
                lda #0
                sta $d012
                lda $d011
                and #%01111111
                sta $d011
                ; Enable raster IRQ
                lda $d01a
                ora #%00000001
                sta $d01a
                ; Disable CIA IRQ: Bit 7 sets the value, Bit 0...4 selects the bits to be set
                lda #%01111111
                ; Acknowledge any pending CIA irq
                sta $dc0d
                lda $dc0d
                cli
                rts

RestoreIRQ      sei
                jsr RestoreClockRaster
                lda #$31
                sta $0314
                lda #$ea
                sta $0315
                ; Disable raster IRQ
                lda $d01a
                and #%11111110
                sta $d01a
                ; Enable CIA IRQ
                lda #%11111111
                sta $dc0d
                lda $dc0d
                cli
                rts

