!zone Preparations
;Once called, never changes
SetGlobals      ; Clear input state on startup and after returning from a game.
                lda #0
                sta bFirePressed
                sta IsLBtnPressed
                sta IsRBtnPressed
                sta bMoved
                sta bLBtnPress
                sta bLBtnRelease
                sta bRBtnPress
                sta bRBtnRelease
                sta exit_code
                ; Leave port 1 selected for SID POTX/POTY conversions.
                lda #$7f
                sta $dc00

                ; Char set at $2000
                lda $d018
                and #%11110001
                ora #%00001000
                sta $d018

                ; Install mouse pointer sprites
                lda #SP_Mouse0
                sta SPRPTR_0
                lda #SP_Mouse1
                sta SPRPTR_1
                lda #CL_BLACK
                sta col0
                lda #CL_WHITE
                sta col1
                jsr boundmus
                lda #0
                sta bMoved
                lda #%11111111
                sta VIC+21
                lda VIC+16
                and #%00000011
                sta VIC+16
                
                ; Colors: bkg, frame, and multicolor
                lda #CL_BLACK
                sta FRAMECOLOR
                lda #CL_LIGHTGRAY
                sta BKGCOLOR
                ; Turn MC on
                jsr MultiColorOn
                lda #CL_DARKBLUE
                sta MULTICOLOR1
                lda #CL_MIDGRAY
                sta MULTICOLOR2
                
                ; Fill GameNamesLo/Hi
                lda #<GameNames
                sta $fb
                lda #>GameNames
                sta $fc
                ldx #0
game_names_loop lda $fb
                sta GameNamesLo,x
                lda $fc
                sta GameNamesHi,x
                ldy StrLen,x
                jsr AddYtoFBFC
                inx
                cpx #NO_OF_GAMES
                bcc game_names_loop
                rts
                rts

