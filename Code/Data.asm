!zone Data
bMoved          !byte 0
bLBtnPress      !byte 0
bLBtnRelease    !byte 0
bRBtnPress      !byte 0
bRBtnRelease    !byte 0
GameNames       !text "SOLITAIRE","FREECELL","MINESWEEP"
StrLen          !byte 9,8,9
GameNamesLo     !byte 0,0,0
GameNamesHi     !byte 0,0,0
dummy           !byte 0
MenuItem        !byte $ff
StartBtnPushed  !byte 0
MouseInfo       !byte 0,0,0,0,0;MouseInfo: xScr,yScr,x,y,xHiByte
GameMode        !byte GM_NORMAL; 0: normal, 1: menu, 255: dialog
DialogMode      !byte 0; 0: shutdown, 1: wait
counter         !byte 0
exit_code       !byte 0
res             !byte 0 ;return value for various functions
MapWidth        !byte 0
MapHeight       !byte 0
bYesBtnPressed  !byte 0
bNoBtnPressed   !byte 0
GameIndex       !byte 0 ; Solitaire = 1, Freecell = 2, Minesweeper = 3
ScrTabLo        !byte $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
                !byte $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98,$c0
ScrTabHi        !byte $04,$04,$04,$04,$04,$04,$04,$05,$05,$05,$05,$05
                !byte $05,$06,$06,$06,$06,$06,$06,$06,$07,$07,$07,$07,$07
; Maps
; Taskbar clock frame: chars $e0-$e7, columns 33-39, aligned with the Start button.
; Clock text: chars $e8-$ec, centered with eight clear pixels beside the hires edges.
; The right border ends two pixels before the taskbar edge.
; Top row uses multicolor; sides/bottom use hires to preserve the Start palette.
; Sprite 6 masks the extra upper edge pixels, draws the blue flag, then
; supplies the two white pixels joining the lower-left frame corner.
; Clock text uses $e8-$ec plus the tails $f0-$f4 in row 24. YSCROLL reloads
; row 24 from ClockLowerScreen at raster 247 to restore the white bottom edge.
TaskbarMap      !bin "Taskbar.bin"
StartBtnDownMap !bin "StartBtnDown.bin"
StartMenuMap    !bin "StartMenu.bin"
ShutDownDlgMap  !bin "ShutDownDlg.bin"
LoadDlgMap      !bin "LoadDlg.bin"
Colors          !bin "Attributes.bin"; per char, thus 256 bytes

*=$2000         
                !bin "chars.bin"

*=$2800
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

WinFlagAddr
!byte $00,$78,$00,$01,$fe,$00,$83,$b7
!byte $00,$af,$33,$00,$3f,$33,$00,$03
!byte $7b,$00,$03,$ff,$00,$03,$b7,$00
!byte $03,$33,$00,$03,$33,$00,$03,$7b
!byte $00,$83,$ff,$00,$af,$87,$00,$3e
!byte $01,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

LAddr
!byte $00,$00,$00,$00,$00,$01,$00,$00
!byte $01,$00,$00,$01,$00,$00,$01,$00
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $01,$00,$00,$01,$00,$00,$01,$00
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$7f,$ff,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00

VertLineAddr
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $01,$00,$00,$01,$00,$00,$01,$00
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $01,$00,$00,$01,$00,$00,$01,$00
!byte $00,$01,$00,$00,$01,$00,$00,$01
!byte $00,$00,$01,$00,$00,$01,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

FlagPartAddr
!byte $00,$00,$00,$00,$00,$00,$00,$40
!byte $00,$00,$c0,$00,$00,$c0,$00,$80
!byte $c0,$00,$ac,$c0,$00,$3c,$c0,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

HorzLineAddr
!byte $ff,$ff,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

WAddr
!byte $c0,$00,$00,$f8,$00,$00,$ff,$00
!byte $00,$ff,$e0,$00,$ff,$fc,$00,$0f
!byte $fc,$00,$01,$fc,$00,$07,$fc,$00
!byte $3f,$f0,$00,$ff,$80,$00,$fe,$00
!byte $00,$ff,$80,$00,$3f,$f0,$00,$07
!byte $fc,$00,$01,$fc,$00,$0f,$fc,$00
!byte $ff,$fc,$00,$ff,$e0,$00,$ff,$00
!byte $00,$f8,$00,$00,$c0,$00,$00,$01

indAddr
!byte $1f,$fc,$00,$1f,$fc,$00,$1f,$fc
!byte $00,$0f,$f8,$00,$03,$e0,$00,$00
!byte $00,$00,$0f,$fc,$00,$1f,$fc,$00
!byte $1f,$fc,$00,$1f,$fc,$00,$1c,$00
!byte $00,$0c,$00,$00,$1f,$fc,$00,$1f
!byte $fc,$00,$1f,$fc,$00,$1f,$fc,$00
!byte $00,$00,$00,$df,$fc,$00,$df,$fc
!byte $00,$df,$fc,$00,$df,$fc,$00,$01

doAddr
!byte $1f,$80,$00,$1c,$00,$00,$03,$e0
!byte $00,$0f,$f8,$00,$0f,$f8,$00,$1e
!byte $3c,$00,$1c,$1c,$00,$1c,$1c,$00
!byte $1c,$1c,$00,$1e,$3c,$00,$0f,$f8
!byte $00,$0f,$f8,$00,$03,$e0,$00,$00
!byte $00,$00,$ff,$fc,$00,$ff,$fc,$00
!byte $ff,$fc,$00,$ff,$fc,$00,$1c,$1c
!byte $00,$18,$0c,$00,$1c,$1c,$00,$01

wsAddr
!byte $19,$8c,$00,$1f,$9c,$00,$1f,$b8
!byte $00,$0f,$38,$00,$0f,$30,$00,$00
!byte $00,$00,$1c,$00,$00,$1f,$80,$00
!byte $1f,$f0,$00,$1f,$fc,$00,$07,$fc
!byte $00,$01,$fc,$00,$07,$fc,$00,$1f
!byte $e0,$00,$1f,$80,$00,$1f,$e0,$00
!byte $07,$fc,$00,$01,$fc,$00,$07,$fc
!byte $00,$1f,$fc,$00,$1f,$f0,$00,$01

sAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$70,$00
!byte $0c,$f8,$00,$1d,$f8,$00,$1d,$dc
!byte $00,$1d,$8c,$00,$19,$8c,$00,$01

tvGrayAddr
!byte $00,$00,$00,$07,$00,$00,$1f,$c0
!byte $00,$27,$f3,$80,$39,$fc,$c0,$2e
!byte $7e,$20,$23,$99,$60,$20,$e7,$60
!byte $20,$37,$60,$20,$17,$60,$20,$17
!byte $60,$20,$17,$60,$20,$17,$40,$38
!byte $17,$00,$3e,$17,$00,$0f,$97,$00
!byte $03,$f6,$00,$00,$f4,$00,$00,$30
!byte $00,$00,$00,$00,$00,$00,$00,$0c

tvBlackAddr
!byte $07,$00,$00,$18,$c0,$00,$20,$3f
!byte $80,$58,$0c,$60,$46,$03,$30,$51
!byte $81,$d0,$5c,$66,$90,$5f,$18,$90
!byte $5f,$c8,$90,$5f,$e8,$90,$5f,$e8
!byte $90,$5f,$e8,$90,$5f,$e8,$a0,$47
!byte $e8,$c0,$41,$e8,$80,$30,$68,$80
!byte $0c,$09,$00,$03,$0a,$00,$00,$cc
!byte $00,$00,$30,$00,$00,$00,$00,$00

MineBlackAddr
!byte $00,$00,$00,$00,$70,$00,$00,$f8
!byte $00,$1b,$06,$c0,$1c,$01,$c0,$08
!byte $00,$80,$10,$01,$c0,$10,$00,$c0
!byte $20,$61,$e0,$60,$92,$f0,$60,$95
!byte $70,$60,$62,$f0,$20,$05,$e0,$10
!byte $aa,$c0,$19,$55,$c0,$0f,$ab,$80
!byte $1f,$ff,$c0,$1b,$fe,$c0,$00,$f8
!byte $00,$00,$70,$00,$00,$00,$00,$00

MineWhiteAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$f0,$00,$03,$a0,$00,$05
!byte $40,$00,$0e,$00,$00,$0c,$00,$00
!byte $18,$00,$00,$10,$00,$00,$10,$00
!byte $00,$10,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

KingBlackAddr
!byte $1f,$ff,$fc,$10,$55,$58,$0d,$55
!byte $50,$05,$00,$20,$02,$3f,$e0,$7e
!byte $40,$30,$81,$80,$28,$81,$1d,$e8
!byte $81,$26,$70,$81,$02,$28,$e7,$02
!byte $28,$99,$02,$28,$81,$07,$28,$81
!byte $18,$a8,$81,$57,$36,$81,$00,$29
!byte $81,$08,$a9,$81,$ca,$a6,$81,$3a
!byte $d8,$ff,$05,$00,$00,$00,$00,$00

KingWhiteAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $3f,$c0,$00,$7f,$c0,$00,$e2,$00
!byte $00,$d1,$00,$00,$fd,$c0,$00,$fd
!byte $c0,$00,$fd,$c0,$00,$f8,$c0,$00
!byte $e7,$40,$00,$a8,$c0,$00,$ff,$c0
!byte $00,$f0,$40,$00,$30,$40,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

SolitaireBlackAddr
!byte $03,$ff,$80,$07,$ff,$c0,$0f,$ff
!byte $c0,$10,$01,$c0,$10,$01,$c0,$10
!byte $01,$c0,$10,$01,$e0,$10,$01,$90
!byte $3f,$3f,$08,$61,$21,$90,$ae,$dd
!byte $60,$a8,$05,$20,$68,$05,$20,$28
!byte $05,$20,$28,$05,$20,$28,$05,$20
!byte $28,$05,$20,$28,$05,$40,$28,$05
!byte $80,$2f,$fd,$00,$00,$00,$00,$00

SolitaireRedAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$02,$08,$00,$07
!byte $1c,$00,$07,$1c,$00,$02,$08,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$01

BalkenAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
!byte $ff,$ff,$ff,$ff,$ff,$ff,$ff,$06

DriveGrayAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $1f,$ff,$c0,$20,$00,$40,$40,$00
!byte $c0,$80,$01,$c0,$80,$01,$c0,$80
!byte $01,$c0,$88,$01,$c0,$88,$01,$c0
!byte $88,$01,$c0,$88,$01,$c0,$80,$01
!byte $80,$ff,$ff,$00,$00,$00,$00,$0c

DriveBlackAddr
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$00,$00,$00
!byte $00,$00,$00,$00,$00,$20,$00,$00
!byte $20,$00,$00,$20,$00,$00,$20,$00
!byte $00,$20,$00,$00,$20,$1f,$fc,$20
!byte $00,$00,$20,$00,$00,$20,$00,$00
!byte $40,$00,$00,$80,$7f,$ff,$00,$01

!align 63, 0
ClockMaskBlueUpAddr
!byte $80,$00,$02,$80,$00,$02,$80,$00,$02
!fill 9,0
!byte $00,$40,$00,$00,$c0,$00,$00,$c0,$00
!byte $80,$c0,$00,$ac,$c0,$00,$3c,$c0,$00
!fill 15,0
!byte $c0,$00,$00; white bottom-left clock corner at raster 249
!fill 10,0

ClockMaskBlueDownAddr
!byte $80,$00,$02,$80,$00,$02,$80,$00,$02
!fill 12,0
!byte $00,$40,$00,$00,$c0,$00,$00,$c0,$00
!byte $80,$c0,$00,$ac,$c0,$00,$3c,$c0,$00
!fill 12,0
!byte $c0,$00,$00; white bottom-left clock corner at raster 249
!fill 10,0

*=$3800
ClockLowerScreen
!fill 960,0
!byte $f5,$f6,$f6,$f6,$f6,$f7,$f8
!fill 26,$f9
!byte $fa,$f7,$f7,$f7,$f7,$f7,$fb
!fill 24,0; unused screen bytes and the copied sprite pointer table
