; Output files are configured by .vscode/build.ps1.

; To Do:
; * Loader implementieren

!source "Constants.asm"

*=$0801
; BASIC 10 SYS2061 (!basic)
!byte $0b,$08,$0a,$00,$9e,$32,$30,$36,$31,$00,$00,$00

                lda #0
                sta $9d; no kernal messages ("SEARCHING FOR ..." etc)
Restart         lda $d011
                and #$ef; keep initialization and drawing invisible
                sta $d011
                jsr SetGlobals
                jsr ClearScreen
                jsr DrawTaskbar
                jsr InstallIRQ

                ; Let the new IRQ run through a full frame before showing the
                ; desktop, so sprites 2-7 no longer contain the game's setup.
-               bit $d011
                bpl -
-               bit $d011
                bmi -
-               lda $d012
                cmp #250
                bcc -
                lda $d011
                ora #$10
                sta $d011

MainLoop        lda exit_code
                beq CheckInput
                ldx #0
                stx exit_code
                cmp #EC_LOAD
                beq GoLoadGame
                cmp #EC_GAMEEXIT
                bne CheckInput
                jmp Exit

CheckInput      lda bRBtnPress
                bne RBtnPress
                lda bRBtnRelease
                bne RBtnRelease
                lda bLBtnPress
                bne LBtnPress
                lda bLBtnRelease
                bne LBtnRelease
                lda bMoved
                bne Moved
                jmp MainLoop

RBtnPress       lda #0
                sta bRBtnPress
                jsr OnRBtnPress
                jmp MainLoop

RBtnRelease     lda #0
                sta bRBtnRelease
                jsr OnRBtnRelease
                jmp MainLoop

LBtnPress       lda #0
                sta bLBtnPress
                jsr OnLBtnPress
                jmp MainLoop

LBtnRelease     lda #0
                sta bLBtnRelease
                jsr OnLBtnRelease
                jmp MainLoop

Moved           lda #0
                sta bMoved
                jsr OnMouseMove
                jmp MainLoop

GoLoadGame      ; Finish the visible frame before changing screen/raster setup.
-               bit $d011
                bpl -
                sei
                lda $d011
                and #239
                sta $d011
                lda #0
                sta $d015; hide the menu's sprites throughout loading
                jsr RestoreIRQ; RestoreClockRaster now runs with DEN already clear
                ; Start loading
                jsr LoadGame
                ; Each game enables the display after preparing its own screen.
                lda #1; compatibility: older loaded games expect mouse mode
                sta $4c00
                jsr $4e00 ;<--- Start the game
                lda #0
                sta GameIndex
                jmp Restart

Exit            lda #0
                sta 198; number of chars in keyboard buffer
                sta VIC+21
                jsr RestoreIRQ
                jsr MultiColorOff
                jsr $e544; clear screen
                lda #21
                sta $d018
                lda #14
                sta FRAMECOLOR
                lda #6
                sta BKGCOLOR
                lda #0
                sta $de00
                JMP ($FFFC)
;=============================================

!source "Events.asm"
!source "Joystick.asm"
!source "Mouse.asm"
!source "Preparations.asm"
!source "IRQ.asm"
!source "ClockRaster.asm"
!source "Graphics.asm"
!source "GameGraphics.asm"
!source "Math.asm"
!source "GameLoading.asm"
!source "Data.asm"
