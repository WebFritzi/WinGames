!zone Kernal
ConfigKernal    lda #0
                sta $9d; kernal messages off
DisableSTOP     LDA #234
                STA $0328
                rts
                
                
DefaultKernal   lda #128
                sta $9d; kernal messages on
EnableSTOP      LDA #237
                STA $0328
                rts
                
                
lname           !text "STATSCELL,P,R"
lname_end
sname           !text "@0:STATSCELL"
sname_end


LoadStats       ; Turn off screen
                lda $d011
                and #%11101111
                sta $d011

                LDA #lname_end-lname
                LDX #<lname
                LDY #>lname
                JSR $FFBD     ; call SETNAM
                LDA #$01
                LDX $BA       ; last used device number
                BNE skip1
                LDX #$08      ; default to device 8
skip1
                LDY #$00; ignore old standalone addresses in statistics files
                JSR $FFBA     ; call SETLFS

                LDX #<Stats_Time0
                LDY #>Stats_Time0
                LDA #$00      ; $00 means: load to memory (not verify)
                JSR $FFD5     ; call LOAD
                BCS eror      ; if carry set, a load error has happened
                 
tos             ; GameScreenReady enables the display after drawing.

                RTS
eror            ; Accumulator contains BASIC error code
                ; most likely errors:
                ; A = $05 (DEVICE NOT PRESENT)
                ; A = $04 (FILE NOT FOUND)
                ; A = $1D (LOAD ERROR)
                ; A = $00 (BREAK, RUN/STOP has been pressed during loading)
                jmp tos
                RTS


SaveStats       jsr EnableSTOP

                LDA #sname_end-sname
                LDX #<sname
                LDY #>sname
                JSR $FFBD     ; call SETNAM
                LDX $BA       ; last used device number
                BNE skip
                LDX #$08      ; default to device 8
skip            LDY #$01
                LDA #$00
                JSR $FFBA     ; call SETLFS

                LDA #<Stats_Time0
                STA $C1
                LDA #>Stats_Time0
                STA $C2

                LDX #<Seconds
                LDY #>Seconds
                LDA #$C1      ; start address located in $C1/$C2
                JSR $FFD8     ; call SAVE
                BCS error    ; if carry set, a save error has happened
                jsr DisableSTOP
                RTS
error           ; Akkumulator contains BASIC error code
                jsr DisableSTOP
                RTS


UpdateTimes     ;if time < time0 then time2 = time1 : time1 = time0 : time0 = time
                ;if time < time1 then time2 = time1 : time 1 = time
                ;if time < time2 then time2 = time
                lda #<Stats_Time0
                sta $fb
                lda #>Stats_Time0
                sta $fc
                jsr IsTimeSmallerThanFBFC
                lda res
                bne best
                
                lda #<Stats_Time1
                sta $fb
                lda #>Stats_Time1
                sta $fc
                jsr IsTimeSmallerThanFBFC
                lda res
                bne second_best
                
                lda #<Stats_Time2
                sta $fb
                lda #>Stats_Time2
                sta $fc
                jsr IsTimeSmallerThanFBFC
                lda res
                bne third_best
                
                rts
                
best            lda Stats_Time1
                sta Stats_Time2
                lda Stats_Time1+1
                sta Stats_Time2+1
                lda Stats_Time0
                sta Stats_Time1
                lda Stats_Time0+1
                sta Stats_Time1+1
                lda Seconds
                sta Stats_Time0
                lda Minutes
                sta Stats_Time0+1
                rts

second_best     lda Stats_Time1
                sta Stats_Time2
                lda Stats_Time1+1
                sta Stats_Time2+1
                lda Seconds
                sta Stats_Time1
                lda Minutes
                sta Stats_Time1+1
                rts

third_best      lda Seconds
                sta Stats_Time2
                lda Minutes
                sta Stats_Time2+1
                rts

; Expects 16 bit value in XY (hilo)
IsTimeSmallerThanFBFC
                ldy #1
                lda #0
                sta res
                lda Minutes
                cmp ($fb),y
                bcc is_smaller
                beq hi_equal
                rts
hi_equal        lda Seconds
                ldy #0
                cmp ($fb),y
                bcc is_smaller
                rts
is_smaller      lda #1
                sta res
                rts

