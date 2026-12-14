!zone Events
;============================================= OnDblClick
;OnDblClick      rts

;============================================= OnButtonPress
; Right Button------------------------------------------------
OnRBtnPress     ;lda $d012
;                cmp #122;254
;                bcc OnRBtnPress
                ;lda #EC_GAMEEXIT
                ;sta exit_code
                rts

; Left Button-------------------------------------------------
OnLBtnPress     jsr GetMouseInfo
                lda GameMode
                bpl ClickInNormalMenuMode
                jmp ClickInDlgMode                
                
ClickInNormalMenuMode
                lda StartBtnPushed
                bne MayCloseSMenu
                jsr IsInStartBtn
                lda res
                bne GotoMenuMode
                rts
GotoMenuMode    lda $d012
                cmp #122;254
                bcc GotoMenuMode
                lda #1
                sta StartBtnPushed
                ;inc $d020
                jsr DrawButtonDown
                ;dec $d020
                rts
MayCloseSMenu   jsr IsInStartMenu
                lda res
                beq CloseStartMenu
                rts
CloseStartMenu  lda $d012
                cmp #254
                bcc CloseStartMenu
                lda #0
                sta StartBtnPushed
                jsr KillStartMenu
                jsr DrawTaskbar
                lda #GM_NORMAL
                sta GameMode
                rts

ClickInDlgMode  jsr IsInYesBtn
                lda res
                bne +
                jsr IsInNoBtn
                lda res
                bne ++
                rts
+               ; Clicked in Yes button
                jsr PressYesBtn
                rts
++              ; Clicked in No button
                jsr PressNoBtn
                rts

;============================================= OnButtonRelease
; Right Button------------------------------------------------
OnRBtnRelease   rts

; Left Button-------------------------------------------------
OnLBtnRelease   jsr GetMouseInfo
                lda GameMode
                beq RelInNormalMode
                bpl RelInMenuMode
                jmp RelInDlgMode
                
;----- Rel jump too far ----------------------
RelInMenuMode   jsr RelInMenuMode2
                rts
RelInNormalMode jsr RelInNormalMode2
                rts
RelInDlgMode    jsr RelInDlgMode2
                rts

;----- In dialog mode ------------------------
RelInDlgMode2   lda bYesBtnPressed
                bne +
                lda bNoBtnPressed
                bne ++
                rts
+               ; Yes button is pressed
                jsr ReleaseYesBtn
                jsr Pause
                jsr KillShutDownDlg
                lda #GM_NORMAL
                sta GameMode
                lda #EC_GAMEEXIT
                sta exit_code
                rts
++              ; No button is pressed
                jsr ReleaseNoBtn
                jsr Pause
                jsr KillShutDownDlg
                lda #GM_NORMAL
                sta GameMode
                rts

;----- In menu mode --------------------------
RelInMenuMode2  jsr IsInBarBox
                lda res
                beq +
                jsr CloseStartMenu
                jsr GetMenuItem
                lda res
                sta SMC_MenuItem+1
                cmp #3
                bcc RelInGame
                ; Clicked in Shutdown
                jsr ShowShutDownDlg
                rts
RelInGame       jsr ShowLoadDlg
                jsr LongPause
                lda #GM_NORMAL
                sta GameMode
SMC_MenuItem    lda #$00; is filled
                ;tax
                ;inx
                sta GameIndex
                lda #EC_LOAD
                sta exit_code
+               rts

;----- In normal mode ------------------------
RelInNormalMode2
                lda StartBtnPushed
                bne +
                rts
+               lda #GM_MENU
                sta GameMode
                rts

Pause           ldx #32
                lda #0
                sta dummy
-               dec dummy
                bne -
                dex
                bne -
-               lda $d012
                bne -
                rts

LongPause       lda #3
                sta dummy
---             ldy #0
--              ldx #0
-               dex
                bne -
                dey
                bne --
                dec dummy
                bne ---
                rts
                
;============================================= OnMouseMove
OnMouseMove     lda GameMode
                beq MovInNormalMode
                bpl MovInMenuMode
;----- In dialog mode ------------------------
                lda bFirePressed
                bne fireDLGpressed
                lda IsLBtnPressed
                bne fireDLGpressed
                rts
fireDLGpressed  jsr GetMouseInfo
                jsr IsInYesBtn
                lda res
                bne hover_yes
                jsr IsInNoBtn
                lda res
                bne hover_no
                ; Not in any button
                lda bYesBtnPressed
                beq +
                jsr ReleaseYesBtn
                rts
+               lda bNoBtnPressed
                beq +
                jsr ReleaseNoBtn
                rts
hover_yes       ; Hovers Yes button
                lda bYesBtnPressed
                bne +
                jsr PressYesBtn
                rts
hover_no        ; Hovers No button
                lda bNoBtnPressed
                bne +
                jsr PressNoBtn
+               rts

;----- In normal mode ------------------------
MovInNormalMode rts

;----- In menu mode --------------------------
MovInMenuMode   rts
;=============================================

