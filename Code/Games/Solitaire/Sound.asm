!zone Sound
RattleDelay = 3
Freq            !byte 0
Freqs           !byte 30,31,32,33,34,35,36,37,38;30,32,34,36,38,40,42,44,46

SimpleCardSound lda #0
                sta sid
                sta sid+4
                sta sid+5
                sta sid+6
                ; frequency hi
                lda Freq
                sta sid+1
                ; turn on waveform
                lda #129
                sta sid+4
                rts

PlaceCardSound  lda Stats_SoundOn
                beq no_sound
                lda #15
                sta Freq
                jsr SimpleCardSound
                
                ldx #0
                ldy #30
noploop         dex
                bne noploop
                dey
                bne noploop
                
                lda #20
                sta Freq
                jsr SimpleCardSound
no_sound        rts

                

StartRattle     lda Stats_SoundOn
                beq no_sound
                lda #RattleDelay
                sta RattleCounter1
                lda #7
                sta RattleCounter2
                lda #1
                sta RattleSoundOn
                rts

