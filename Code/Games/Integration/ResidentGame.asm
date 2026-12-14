; Shared direct entry/return support. WinGames at $0801-$3fff is never copied.
; All games: charset $4000, screen $4800, entry $4e00.
; Card-game sprites $6d80; Minesweep sprites $4c40, extended-color text mode.
; Solitaire: data/pointer code ends below $8000, animation code $8000-$89ff,
; undo code $9d00-$9fff, history $a000-$bfff. Winning reuses that history for
; the first bitmap; the second is $e000-$ff3f. Matrices: $8c00/$cc00.
; Animation caches use $9000-$9cff and $c000-$c8ff. Dialog saves $c400-$cbff
; are used outside the animation. All of these ranges leave WinGames intact.
HostedSetup     lda #0
                sta $d015
                sta $d01a
                sta $d017
                sta $d01b
                sta $d01c
                sta $d01d
                sta $d010
                lda #$7f
                sta $dc0d
                lda $dc0d
                lda HostedCpuPort
                and #$fe; undo records use RAM under BASIC, KERNAL/I/O stay on
                sta $01
                lda #$0b
                sta $d011
                lda #8
                sta $d016
                lda #$20; screen $4800, charset $4000, VIC bank 1
                sta $d018
                lda $dd02
                ora #3
                sta $dd02
                lda $dd00
                and #$fc
                ora #2
                sta $dd00
                lda #$ff
                sta $dc02
                lda #0
                sta $dc03
                lda #$81
                sta $dc0d
                rts

HostedReturn    bit $d011
                bpl HostedReturn
                sei
                lda #$0b
                sta $d011
                lda #0
                sta $d015
                sta $d01a
                sta $d418
                sta 198
HostedVideoChange
                lda #8
                sta $d016
                lda #$15
                sta $d018
                lda $dd02
                ora #3
                sta $dd02
                lda $dd00
                ora #3; VIC bank 0, display stays blank until WinGames is ready
                sta $dd00
                jsr DefaultKernal
                jsr RestoreIRQ
                sei
                lda HostedCpuPort
                sta $01
                ldx HostedStack
                txs
                cli
                rts
HostedStack     !byte 0
HostedCpuPort   !byte $37
