!zone ____________Events______________
;============================================= OnButtonPress
OnLBtnPress     jsr MouseToScr
                lda $d001
                sta Rect+2
                lda GameMode
                cmp #GM_NORMAL
                bne +
                lda bMayFillEmAll
                beq +
                jsr IsInButton
                lda res
                beq +
                jsr PressButton
                lda #1
                sta bMouseInButton
                sta bButtonPressing
+               cmp #GM_DIALOG
                bne pr_not_in_btn
                ; Pressed in Dialog Mode
                lda DialogMode
                cmp #DM_INSTRUCTS
                beq pr_instructs
                cmp #DM_ABOUT
                beq pr_about
                cmp #DM_STATS
                beq pr_stats
                cmp #DM_OPTIONS
                beq pr_options
                cmp #DM_NEW
                beq pr_newexit
                cmp #DM_EXIT
                beq pr_newexit
                cmp #DM_WON
                beq pr_won
                rts
pr_about        jsr IsInAboutDlgBtn
-               lda res
                beq pr_not_in_btn
                jsr PressOk
                rts
pr_instructs    jsr IsInInstDlgBtn
                jmp -
pr_stats        jsr IsInStatsDlgBtn
                jmp -
pr_options      jsr IsInOptsDlgBtn
                jmp -
pr_newexit      jsr IsInYesNoBtns
-               lda res
                beq pr_not_in_btn
                lda VIC
                cmp #208
                bcc yes
                cmp #216
                bcc pr_not_in_btn
                jsr PressNo
                rts
yes             jsr PressYes
                rts
pr_won          jsr IsInWonDlgBtns
                jmp -
pr_not_in_btn   rts

;============================================= OnDoubleClick
OnDoubleClick   lda GameMode
                cmp #GM_NORMAL
                bne +
                lda Offset
                bne +
                jsr PressToScr
                jsr DoubleClick
+               rts

;============================================= OnButtonRelease

OnLBtnRelease   lda GameMode
                bne release_live_position
                jsr ReleaseToScr
                jmp RelInNormalMode
release_live_position
                jsr MouseToScr
                lda VIC+1
                sta Rect+2
                lda GameMode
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
RelInDlgMode2   lda DialogMode
                cmp #DM_INSTRUCTS
                beq instructs
                cmp #DM_ABOUT
                beq about
                cmp #DM_NEW
                beq asknew
                cmp #DM_EXIT
                beq askexit
                cmp #DM_STATS
                beq stats
                cmp #DM_WON
                beq won
                cmp #DM_OPTIONS
                beq options
                rts
about           jsr IsInAboutDlgBtn
                lda res
                beq not_in_dlg_btn
same2           jsr ReleaseOk
                jsr Pause
                jsr GotoNormalMode
                rts
instructs       jsr IsInInstDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr same2
                lda #1
                sta TimerOn
                rts
stats           jsr IsInStatsDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr same2
                lda WonFlag
                bne start_over
                rts
start_over      lda #0
                sta WonFlag
                lda #1
                sta bRestart
                rts
askexit         lda #<bExit
                sta here+1
                lda #>bExit
                sta here+2
                jmp asknewexit
asknew          lda #<WonFlag
                sta here+1
                lda #>WonFlag
                sta here+2
                jmp asknewexit
not_in_dlg_btn  rts
won             jsr IsInWonDlgBtns
                lda res
                beq not_in_dlg_btn
                lda VIC
                ;ldx #1
                cmp #208
                bcc play_again
                cmp #216
                bcc not_in_dlg_btn
                lda bIsYes
                bne not_in_dlg_btn
                jsr ReleaseNo
                jsr Pause
                lda #1
                sta bExit
                rts
options         jsr ReactOptsDlg
                lda res
                beq +
                jsr ReleaseOk
                jsr Pause
                jsr GotoNormalMode
                jsr SetOptions
+               rts
play_again      lda bIsYes
                bne +
                rts
+               jsr ReleaseYes
                jsr Pause
                jsr RestoreScreen
                jsr ShowStatsDlg
                rts
asknewexit      jsr IsInYesNoBtns
                lda res
                beq not_in_dlg_btn
                lda VIC
                ;ldx #1
                cmp #208
                bcc newexit
                cmp #216
                bcc not_in_dlg_btn
                lda bIsYes
                bne not_in_dlg_btn  
                jsr ReleaseNo
                jsr Pause
                jmp GotoNormalMode
                rts
newexit         lda bIsYes
                bne +
                rts
+               lda #1
here            sta $ffff; put your addr here before calling
                jsr ReleaseYes
                jsr Pause
                ; Increment Stats_Lost
                sed ; set decimal mode
                lda Stats_Lost
                clc
                adc #1
                sta Stats_Lost
                lda Stats_Lost+1
                adc #0
                sta Stats_Lost+1
                cld ; clear decimal mode
                ;
                jsr SaveStats
                jsr ShowStatsDlg
                rts
;----- In menu mode --------------------------
RelInMenuMode2  lda MenuMode
                bne MM_HelpMenu
;MM_GameMenu    ;Game Menu is pulled down
                jsr IsInGameMenu
                lda res
                beq GotoNormalMode
            ;GM_Action
                jsr GotoNormalMode
                jsr GM_Actions
                rts
MM_HelpMenu     ; Help Menu is pulled down
                jsr IsInHelpMenu
                lda res
                beq GotoNormalMode
            ;HM_Action
                jsr GotoNormalMode
                jsr HM_Actions
                rts
GotoNormalMode  lda VIC+21
                and #%11001111
                sta VIC+21
                jsr RestoreScreen
                lda Stats_WithTimer
                beq +
                jsr display_time
+               lda #GM_NORMAL
                sta GameMode
                ; Re-enable clicks before the next button event, even if it
                ; arrives in the same IRQ tick as movement away from the menu.
                lda #1
                sta ProcessDblClk
                rts
;----- In normal mode ------------------------
RelInNormalMode2 lda bButtonPressing
                beq +
                lda #0
                sta bButtonPressing
                jsr IsInButton
                lda res
                beq +
                ; Pressed on button
                jsr FillEmAll
                jsr DrawPiles
                jsr DrawPanel
                jsr ReleaseButton
                lda #1
                sta bWon
                rts
+               lda Offset
                beq +
                ; Offset > 0
                lda bSelected
                bne +
                ; not selected
                jsr IsInPileFrom
                lda res
                bne +
                ; not in PileFrom
                jsr Deselect; back to normal
                rts
+               lda Rect+1
                cmp #1
                bcs rel_in_area
;released in menu
                lda Rect
                cmp #6
                bcc in_game_menu
                cmp #12
                bcc in_help_menu
                rts
in_help_menu    jsr ShowHelpMenu
                rts
in_game_menu    jsr ShowGameMenu
                rts
rel_in_area     lda Rect
                cmp #35
                bcc in_std_piles
                ; here: if clicked in right pane
                jsr ClickedPanel
                rts
in_std_piles    jsr ClickedPiles
                rts
;---------------------------------
IsInPileFrom    lda #0
                sta res
                ;jsr MouseToScr
                lda Rect+1
                bne +
                rts
+               lda Rect
                ldx PileFrom
                cmp Mult5,x
                bcs +
                rts
+               inx
                cmp Mult5,x
                bcc +
                rts
+               lda #1
                sta res
                rts
;============================================= OnMouseMove

OnMouseMove     lda GameMode
                beq MovInNormalMode
                bpl MovInMenuMode
                jmp MovInDlgMode
                
;----- Rel jump too far ----------------------
MovInMenuMode   jsr MovInMenuMode2
                rts
MovInNormalMode jsr MovInNormalMode2
                rts
MovInDlgMode    jsr MovInDlgMode2
                rts

;----- In dialog mode ------------------------
MovInDlgMode2   lda #0
                sta ProcessDblClk
                lda bFirePressed
                bne +
                lda IsLBtnPressed
                bne +
                rts
                ; Mouse or joystick button pressed
+               lda DialogMode
                cmp #DM_INSTRUCTS
                beq prrel_instructs
                cmp #DM_ABOUT
                beq prrel_about
                cmp #DM_STATS
                beq prrel_stats
                cmp #DM_OPTIONS
                beq prrel_options
                cmp #DM_NEW
                beq prrel_newexit
                cmp #DM_EXIT
                beq prrel_newexit
                cmp #DM_WON
                beq prrel_won
                rts
prrel_about     jsr IsInAboutDlgBtn
                lda res
same            beq +
                lda bButtonPressing
                bne ++
                jsr PressOk
                rts
+               lda bButtonPressing
                beq ++
                jsr ReleaseOk
++              rts
prrel_instructs jsr IsInInstDlgBtn
                lda res
                jmp same
prrel_stats     jsr IsInStatsDlgBtn
                lda res
                jmp same
prrel_options   jsr IsInOptsDlgBtn
                lda res
                jmp same
prrel_newexit   jsr IsInYesNoBtns
-               lda res
                beq not_in_btns
                lda VIC
                cmp #208
                bcc in_yes
                cmp #216
                bcc not_in_btns
                ; In No button
                lda bIsYes
                bne not_in_btns
                lda bButtonPressing
                bne ++
                jsr PressNo
                rts
in_yes          lda bIsYes
                beq not_in_btns
                lda bButtonPressing
                bne ++
                jsr PressYes
                rts
not_in_btns     ;Not in buttons
                lda bButtonPressing
                beq ++
                lda bIsYes
                bne +
                jsr ReleaseNo
                rts
+               jsr ReleaseYes
                rts
prrel_won       jsr IsInWonDlgBtns
                jmp -
++              rts
;----- In normal mode ------------------------
MovInNormalMode2
                lda #1
                sta ProcessDblClk
                lda bMayFillEmAll
                beq ++
                ; if buttonpressing==true
                ; {
                ;     if mouseinbutton=false
                ;          if mouseinbutton()
                ;          {   
                ;              mouseinbutton=true
                ;              pressButton()
                ;          }
                ;     if mouseinbutton==true
                ;          if !mouseinbutton()
                ;          {
                ;              mouseinbutton=false
                ;              releaseButton()
                ;          }
                ; }
                lda bButtonPressing
                beq ++
                jsr IsInButton
                lda bMouseInButton
                bne +
                lda res
                beq ++
                lda #1
                sta bMouseInButton
                jsr PressButton
                rts
+               lda res
                bne ++
                lda #0
                sta bMouseInButton
                jsr ReleaseButton
++              rts
;----- In menu mode --------------------------
MovInMenuMode2  lda #0
                sta ProcessDblClk
                jsr MouseToScr
                lda MenuMode
                bne moved_HM_shown
                ;moved while game menu shown
                jsr IsInGameMenu
                lda res
                bne moved_in_GM
                rts
moved_in_GM     jsr GM_SelMenuItem
                rts
moved_HM_shown  jsr IsInHelpMenu
                lda res
                bne moved_in_HM
                rts
moved_in_HM     jsr HM_SelMenuItem
                rts
;=============================================

