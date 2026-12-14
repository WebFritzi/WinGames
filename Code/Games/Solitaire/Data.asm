; Character set
 !if * > GAME_SPRITES { !error "Solitaire main code overlaps sprites" }
*=GAME_CHARSET
;Chars 
                !bin "Atari.bin"

; 9 Sprites (free space for 1 more)
*=GAME_SPRITES
Mousepointer0Addr
!byte $c0,$00,$00,$a0,$00,$00,$90,$00
!byte $00,$88,$00,$00,$84,$00,$00,$82
!byte $00,$00,$84,$00,$00,$88,$00,$00
!byte $a4,$00,$00,$d4,$00,$00,$12,$00
!byte $00,$0a,$00,$00,$0c,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

Mousepointer1Addr
!byte $00,$00,$00,$40,$00,$00,$60,$00
!byte $00,$70,$00,$00,$78,$00,$00,$7c
!byte $00,$00,$78,$00,$00,$70,$00,$00
!byte $58,$00,$00,$08,$00,$00,$0c,$00
!byte $00,$04,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

MenuItemHighliterAddr
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

EmptyPlace1Addr
!byte $7f,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$7f,$ff,$ff
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$0d

EmptyPlace2Addr
!byte $ff,$ff,$fe,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$fe
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$0d

ButtonULAddr
!byte $ff,$ff,$00,$ff,$fe,$00,$80,$00
!byte $00,$80,$00,$00,$80,$00,$00,$80
!byte $00,$00,$80,$00,$00,$80,$00,$00
!byte $80,$00,$00,$80,$00,$00,$80,$00
!byte $00,$80,$00,$00,$80,$00,$00,$80
!byte $00,$00,$80,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

ButtonLRAddr
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $01,$00,$00,$01,$00,$00,$01,$00
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $01,$00,$ff,$ff,$00,$ff,$ff,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

HandOuterAddr
; !byte $08,$00,$00,$14,$00,$00,$14,$00
; !byte $00,$16,$00,$00,$15,$80,$00,$15
; !byte $60,$00,$15,$50,$00,$d5,$50,$00
; !byte $b0,$10,$00,$90,$10,$00,$50,$10
; !byte $00,$40,$10,$00,$20,$10,$00,$30
; !byte $20,$00,$10,$20,$00,$08,$40,$00
; !byte $0f,$c0,$00,$00,$00,$00,$00,$00
; !byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $08,$00,$00,$14,$00,$00,$14,$00
!byte $00,$16,$00,$00,$15,$80,$00,$15
!byte $60,$00,$15,$50,$00,$d5,$50,$00
!byte $b0,$10,$00,$90,$10,$00,$50,$10
!byte $00,$40,$10,$00,$20,$10,$00,$30
!byte $20,$00,$10,$20,$00,$0f,$c0,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

HandInnerAddr
; !byte $00,$00,$00,$08,$00,$00,$08,$00
; !byte $00,$08,$00,$00,$0a,$00,$00,$0a
; !byte $80,$00,$0a,$a0,$00,$0a,$a0,$00
; !byte $4f,$e0,$00,$6f,$e0,$00,$2f,$e0
; !byte $00,$3f,$e0,$00,$1f,$e0,$00,$0f
; !byte $c0,$00,$0f,$c0,$00,$07,$80,$00
; !byte $00,$00,$00,$00,$00,$00,$00,$00
; !byte $00,$00,$00,$00,$00,$00,$00,$01
!byte $00,$00,$00,$08,$00,$00,$08,$00
!byte $00,$08,$00,$00,$0a,$00,$00,$0a
!byte $80,$00,$0a,$a0,$00,$0a,$a0,$00
!byte $4f,$e0,$00,$6f,$e0,$00,$2f,$e0
!byte $00,$3f,$e0,$00,$1f,$e0,$00,$0f
!byte $c0,$00,$0f,$c0,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

bIsYes          !byte 0
bMouseInButton  !byte 0
bButtonPressing !byte 0
bMayFillEmAll   !byte 0
RattleSoundOn   !byte 0
RattleCounter1  !byte 0
RattleCounter2  !byte 0
Mult5           !byte 0,5,10,15,20,25,30,35,40
Offset          !byte 0; From which index to draw pile
UD_HasCards     !byte 0
OneTwoThreeLo   !byte 0,0,0 ;Map addresses of
OneTwoThreeHi   !byte 0,0,0 ;One, Two, and Three
; To save on disk -----------
Stats_Time0     !byte 0,10 ;best, format: sec, min
Stats_Time1     !byte 0,20 ;2nd best
Stats_Time2     !byte 0,30 ;3rd best
Stats_Wins      !byte 0,0
Stats_Lost      !byte 0,0
Stats_WithTimer !byte 1; If 0, timer is not shown and time not considered
Stats_CardColor !byte 9;14; color code for card color
Stats_Pattern   !byte 0; [0,1, or 2]
Stats_SoundOn   !byte 1
;----------------------------
Seconds         !byte 0
Minutes         !byte 0
DigitLo         !byte 0; For conversion
DigitHi         !byte 0; byte to decimal
WonFlag         !byte 0
SelMenuIndex    !byte 255
LastAction      !byte 0,0,0,0;Transfer scratch: source, target, card count, old target length
UpperCard       !byte 0
MapColor        !byte 0
PileFrom        !byte 0
PileTo          !byte 0
PileIndexFrom   !byte 0
bSelected       !byte 0
SelPileInd      !byte 0
PileLength      !byte 0
Mult19          !byte 0,19,38,57,76,95,114,133
PileVisibleInd  !byte 0
xPos            !byte 0
yPos            !byte 0
xPosDB          !byte 0
yPosDB          !byte 0
dummy           !byte 0
ValueToChar     !byte 65,50,51,52,53,54,55,56,57,88,74,81,75;<-----------------------
SuitToChar      !byte 46,47,45,44
Suit            !byte 0;0,1,2,3
SuitCmp         !byte 0
Value           !byte 0;0-12
ValueCmp        !byte 0
Piles           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile1           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile2           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile3           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile4           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile5           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile6           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Pile7           !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Aces            !byte 255,255,255,255
PileLengths     !byte 0,0,0,0,0,0,0,0,0,0,0,0
PileVisibleInds !byte 0,1,2,3,4,5,6,24
DummyPile       !byte 255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255
Deck            !byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19
                !byte 20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35
                !byte 36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51
TimerOn         !byte 1
Timer           !byte 60; counts down from 60 to 0
exit_code       !byte 0
; Exit codes
bMoved          !byte 0;
bLBtnPress      !byte 0;
bLBtnRelease    !byte 0;
bDblClk         !byte 0;
bRestart        !byte 0;
bWon            !byte 0;
bExit           !byte 0;
;------------------------------------
dx              !byte 0 ;joystick
dy              !byte 0 ;directions
res             !byte 0 ;return value for various functions
Rect            !byte 0,0,0,0
counter         !byte 0
GameMode        !byte GM_NORMAL; 0: normal, 1: menu, 255: dialog
MenuMode        !byte 0; 0: MM_GAME, 1: MM_HELP
DialogMode      !byte 0;0: exit dlg, 1: won dlg, 2: stats dlg, 3: too many cards dlg, 4: instructions dlg, 5: about
MapWidth        !byte 0
MapHeight       !byte 0
ScrTabLo        !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98,$c0
ScrTabHi        !byte $04,$04,$04,$04,$04,$04,$04,$05,$05,$05,$05,$05
                !byte $05,$06,$06,$06,$06,$06,$06,$06,$07,$07,$07,$07,$07
;To be filled
DBScrTabLo      !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98
DBScrTabHi      !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98
DBColTabLo      !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98
DBColTabHi      !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98

Colors          !bin "attribs.bin"; per char, thus 256 bytes
MenuMap         !bin "MenuMap.bin"
HelpMenuMap     !bin "HelpMenuMap.bin"
FullCardMap     !bin "FullCardMap.bin"
CoverCardMap    !bin "CoverCardMap.bin"
GameMenuMap     !bin "GameMenuMap.bin"
DBScrMap        !bin "GreenStripMap.bin"
DBColMap        !bin "GreenStripMap.bin"
Won_DlgMap      !bin "WonDlgMap.bin"
Instr_DlgMap    !bin "InstrDlgMap.bin"
About_DlgMap    !bin "AboutDlgMap.bin"
RUSure_DlgMap   !bin "AreYouSureDlgMap.bin"
Stats_DlgMap    !bin "StatsDlgMap.bin"
AcesMap         !bin "AcesMap.bin"
UDMap           !bin "UDMap.bin"
One             !bin "One.bin"
Two             !bin "Two.bin"
Three           !bin "Three.bin"
OptionsDlgMap   !bin "OptionsDlgMap.bin"
ButtonMap       !bin "ButtonMap.bin"
ButtonPrMap     !bin "ButtonPrMap.bin"
UndoValid       !byte 0
UndoStackPtr    !word UNDO_STACK
UndoNextPtr     !word 0
UndoAction      !byte 0,0,0
UndoStockIndex  !byte 0
UndoFull        !byte 0
UndoErrorMap    !bin "UndoErrorDlgMap.bin"
