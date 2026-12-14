!source "Constants.asm"

; Resident WinGames stays below $4000. This game executes directly at $4e00.
*=$4e00
GameEntry       sei
                tsx
                stx HostedStack
                lda $01
                sta HostedCpuPort
                jsr HostedSetup
GamePrepared
                jsr SetGlobals
                jsr InstallIRQ
                jsr LoadStats
                jsr SetColor
StartGame       jsr Initialize
                ldy #CL_DARKGREEN
                jsr ClearScreen
                jsr DrawMenu
                jsr ShuffleDeck
                jsr DeckToPiles
                ; Show the cleared table before drawing the piles progressively.
GameScreenReady lda $d011
                ora #$10
                sta $d011
                jsr StartRattle
                jsr DrawPiles
                jsr DrawPanel

;Exit codes:
; 00000001 dbl click
; 00000010 btn press
; 00000100 btn release
; 00001000 mouse moved
; 00010000 exit program to BASIC
; 00100000 player has won the game
; 01000000 restart game 
MainLoop        jsr CheckUndoFull
                jsr UpdateMousePointer
                lda bRestart
                asl
                ora bWon
                asl
                ora bExit
                asl
                ora bMoved
                asl
                ora bLBtnRelease
                asl
                ora bLBtnPress
                asl
                ora bDblClk
                beq MainLoop

                sta exit_code
                and #%00000001
                bne DblClk        ;<--
                lda exit_code
                and #%00000010
                bne LBtnPress     ;<--
                lda exit_code
                and #%00000100
                bne LBtnRelease   ;<--
                lda exit_code
                and #%00001000
                bne Moved         ;<--
                lda exit_code
                and #%00010000
                bne Exit          ;<--
                lda exit_code
                and #%00100000
                bne Won           ;<--
                lda exit_code
                and #%01000000
                bne Restart       ;<--
                
DblClk          lda #0
                sta bDblClk
                jsr OnDoubleClick
                jmp MainLoop

LBtnRelease     lda #0
                sta bLBtnRelease
                jsr OnLBtnRelease
                jmp MainLoop

Moved           lda #0
                sta bMoved
                jsr OnMouseMove
                jmp MainLoop

LBtnPress       lda #0
                sta bLBtnPress
                jsr OnLBtnPress
                jmp MainLoop

Won             lda #0
                sta bWon
                sta TimerOn
                ; Increment Stats_Wins
                sed ; set decimal mode
                lda Stats_Wins
                clc
                adc #1
                sta Stats_Wins
                lda Stats_Wins+1
                adc #0
                sta Stats_Wins+1
                cld ; clear decimal mode
                ;
                jsr UpdateTimes
                jsr WinAnimation
                jsr ShowWonDlg
                jsr SaveStats
                lda #1
                sta WonFlag
                jmp MainLoop

Restart         lda #0
                sta bRestart
                jmp StartGame

Exit
                jmp HostedReturn

!source "Events.asm"
!source "MenuActions.asm"
!source "MenuRoutines.asm"
!source "Joystick.asm"
!source "Mouse.asm"
!source "Preparations.asm"
!source "IRQ.asm"
!source "ConnectingGameAndGraphics.asm"
!source "Graphics.asm"
!source "CardDrawing.asm"
!source "GeneralDialogRoutines.asm"
!source "Math.asm"
!source "Game.asm"
!source "Kernal.asm"
!source "Sound.asm"
 !source "../Integration/ResidentGame.asm"
!source "MouseJoystickChoice.asm"
!source "Data.asm"
HostedMapEnd = *
*=$9d00
!source "Undo.asm"
HostedUndoEnd = *
!if * > $a000 { !error "Solitaire undo code overlaps its action stack" }
* = HostedMapEnd
!source "MousePointer.asm"
HostedDataEnd = *
!if * > $8000 { !error "Solitaire data overlaps animation code" }
!source "WinAnimation.asm"
HostedAnimationDataEnd = *
!if * > $4e00 { !error "Animation variables overlap the game entry" }
