!zone ____________Events______________
PendingSelection !byte 0; defer the first selection until a double click is ruled out
PendingPile      !byte 0
PendingMouseInfo !byte 0,0,0,0,0
SuppressRelease !byte 0; consume the release following an accepted double click

;============================================= OnButtonPress
OnLBtnPress     jsr ClearCardIdentify
                jsr CaptureClickPosition

                ; A second click on the same pile cancels the pending selection,
                ; so a double click never paints the first click's highlight.
                lda PendingSelection
                beq SinglePress
                lda dc_counter
                beq CommitPendingPress
                jsr GetClickPile
                bcs CommitPendingPress
                cpx PendingPile
                bne CommitPendingPress
                lda #0
                sta PendingSelection
                sta dc_counter
                lda #1
                sta SuppressRelease
                sta bDblClk
                rts

                ; Different target: commit the first click before handling the
                ; second, allowing a quick select-and-transfer without waiting.
CommitPendingPress
                jsr FinishPendingSelection
SinglePress     lda #dc_delay
                sta dc_counter
                lda GameMode
                cmp #GM_MENU
                bne +
                ; In Menu Mode
                lda MouseInfo+3
                sec
                sbc #62
                lsr
                lsr
                lsr
                lsr
                sta ClickedMenuIndex
                rts
+               cmp #GM_DIALOG
                bne +
                ; In DLG Mode
                lda DialogMode
                cmp #DM_INSTRUCTS
                beq pr_instructs
                cmp #DM_ABOUT
                beq pr_tmc_abot_thx
                cmp #DM_STATS
                beq pr_stats
                cmp #DM_NEW
                beq pr_newexit
                cmp #DM_EXIT
                beq pr_newexit
                cmp #DM_WON
                beq pr_won
                cmp #DM_TOOMANYCARDS
                beq pr_tmc_abot_thx
                cmp #DM_THANKS
                beq pr_tmc_abot_thx
                rts

pr_tmc_abot_thx jsr IsInTMCDlgBtn
-               lda res
                beq pr_not_in_btn
                jmp PressOk
pr_instructs    jsr IsInInstDlgBtn
                jmp -
pr_stats        jsr IsInStatsDlgBtn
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
+               rts

;============================================= OnDoubleClick
OnDoubleClick   jsr ClearCardIdentify
                lda GameMode
                cmp #GM_NORMAL
                bne +
                lda PileViewOffset
                bne +; like Solitaire, do not auto-transfer while browsing
                jsr GetClickPile
                bcs +
                cpx #8
                bcs DoubleClickCard
                jsr GetPilePosAbstr
                lda SelPilePos
                cmp #$ff
                bne DoubleClickCard
                jsr MarkPile; the collapsed row is navigation, not a card
                rts
DoubleClickCard
                jsr DoubleClick
+               rts

;============================================= OnButtonRelease
OnLBtnRelease   lda SuppressRelease
                beq RegularRelease
                lda #0
                sta SuppressRelease
                rts
RegularRelease  lda GameMode
                bne ReleaseNow
                lda bSelected
                bne ReleaseNow
                ; Like Solitaire: a click outside an unselected lower-part
                ; view restores the normal pile and consumes that click.
                lda PileViewOffset
                beq ReleaseInView
                jsr GetClickPile
                bcs ClosePileView
                cpx PileViewPile
                bne ClosePileView
ReleaseInView
                lda dc_counter
                beq ReleaseNow; long press already ruled out a double click
                jsr GetClickPile
                bcs ReleaseNow; menus and foundations still react immediately
                stx PendingPile
                ldx #4
SavePendingMouse lda MouseInfo,x
                sta PendingMouseInfo,x
                dex
                bpl SavePendingMouse
                lda #1
                sta PendingSelection
                rts
ReleaseNow      jmp HandleLBtnRelease

ClosePileView   lda #0
                sta PileViewOffset
                sta PendingSelection
                ldx PileViewPile
                jsr UpdatePile
                rts

; Return the clicked card area in X (0-7 piles, 8-11 free cells), C clear.
GetClickPile    lda GameMode
                bne NotCardArea
                lda MouseInfo+1
                beq NotCardArea
                cmp #4
                bcs ClickPileArea
                lda MouseInfo
                cmp #20
                bcs NotCardArea
ClickPileArea   lda #5
                sta modulo
                lda MouseInfo
                jsr Mod
                lda MouseInfo+1
                cmp #4
                bcs ClickPileValid
                txa
                clc
                adc #8
                tax
ClickPileValid  clc
                rts
NotCardArea     sec
                rts

; Run in the main loop, never draw from the IRQ. Preserve the current click's
; position when committing an earlier pending selection at another position.
ProcessPendingSelection
                lda dc_counter
                bne PendingSelectionDone
FinishPendingSelection
                lda PendingSelection
                beq PendingSelectionDone
                lda #0
                sta PendingSelection
                lda GameMode
                ora bSelected
                bne PendingSelectionDone
                ldx #4
LoadPendingMouse lda MouseInfo,x
                pha
                lda PendingMouseInfo,x
                sta MouseInfo,x
                dex
                bpl LoadPendingMouse
                jsr HandleLBtnRelease
                ldx #0
RestoreClickMouse pla
                sta MouseInfo,x
                inx
                cpx #5
                bcc RestoreClickMouse
PendingSelectionDone
                rts

HandleLBtnRelease
                jsr ClearCardIdentify
                lda GameMode
                beq RelInNormalMode
                bpl RelInMenuMode
                jmp RelInDlgMode
                
;----- Rel jump too far ----------------------
RelInMenuMode   jmp RelInMenuMode2
RelInNormalMode jmp RelInNormalMode2
RelInDlgMode    jmp RelInDlgMode2
;----- In dialog mode ------------------------
RelInDlgMode2   lda DialogMode
                cmp #DM_ABOUT
                beq about
                cmp #DM_TOOMANYCARDS
                beq too_many_cards
                cmp #DM_THANKS
                beq thanks
                cmp #DM_INSTRUCTS
                beq instructs
                cmp #DM_NEW
                beq asknew
                cmp #DM_EXIT
                beq askexit
                cmp #DM_STATS
                beq stats
                cmp #DM_WON
                beq won
                rts
about           jsr IsInTMCDlgBtn
                lda res
                beq not_in_dlg_btn
same2           jsr ReleaseOk
                jsr Pause2
                jsr GotoNormalMode
                rts
too_many_cards  jsr IsInTMCDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr ReleaseOk
                jsr Pause2
                jsr RestoreScreen
                lda #GM_NORMAL
                sta GameMode
                rts
instructs       jsr IsInInstDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr same2
                lda #1
                sta TimerOn
                rts
asknew          lda #<bRestart
                sta here+1
                lda #>bRestart
                sta here+2
                jmp asknewexit
askexit         lda #<ExitPending
                sta here+1
                lda #>ExitPending
                sta here+2
                jmp asknewexit
stats           jmp Stats; see below
thanks          jsr IsInTMCDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr same2
                lda #1
                sta bExit
not_in_dlg_btn  rts
won             jsr IsInWonDlgBtns
                lda res
                beq not_in_dlg_btn
                lda VIC
                cmp #208
                bcc +
                cmp #216
                bcc not_in_dlg_btn
                lda bIsYes
                bne not_in_dlg_btn
                jsr ReleaseNo
                jsr Pause2
                jsr RestoreScreen
                lda #0
                sta PlayAgainFlag
                jmp ShowStatsDlg
+               lda bIsYes
                beq not_in_dlg_btn
                jsr ReleaseYes
                jsr Pause2
                jsr RestoreScreen
                jsr ShowStatsDlg
                lda #1
                sta PlayAgainFlag
                rts
Stats           jsr IsInStatsDlgBtn
                lda res
                beq not_in_dlg_btn
                jsr ReleaseOk
                jsr Pause2
                lda WonFlag
                ora ExitPending
                bne +
                jmp GotoNormalMode
+               lda #0
                sta WonFlag
                sta ExitPending
                lda PlayAgainFlag
                pha
                lda #0
                sta PlayAgainFlag
                pla
                bne start_over
                jsr RestoreScreen
                jsr ShowThanksDlg
                rts
start_over      jsr GotoNormalMode
                lda #1
                sta bRestart
foff            rts
asknewexit      jsr IsInYesNoBtns
                lda res
                beq foff
                lda VIC
                cmp #208
                bcc newexit
                cmp #216
                bcc foff
                lda bIsYes
                bne foff
                jsr ReleaseNo
                jsr Pause2
                jmp GotoNormalMode
newexit         lda bIsYes
                bne +
                rts
+               lda #1
here            sta $ffff; put your addr here before calling (bExit or bRestart)
                jsr ReleaseYes
                jsr Pause2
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
                lda ExitPending
                beq +
                jsr RestoreScreen
+               jmp ShowStatsDlg
;----- In menu mode --------------------------
RelInMenuMode2  lda MenuMode
                bne MM_HelpMenu
                ; Possibly (!) Clicked in Game Menu
                jsr IsInGameMenu
                lda res
                beq GotoNormalMode
            ;GM_Action
                jsr GotoNormalMode
                jsr GM_Actions
                rts
MM_HelpMenu     ; Possibly (!) Clicked in Help Menu
                jsr IsInHelpMenu
                lda res
                beq GotoNormalMode
            ;HM_Action
                jsr GotoNormalMode
                jsr HM_Actions
                rts
GotoNormalMode  lda #%00001111
                sta VIC+21
                jsr RestoreScreen
                jsr display_time
                lda #GM_NORMAL
                sta GameMode
                rts
;----- In normal mode ------------------------
RelInNormalMode2
                lda MouseInfo+1
                cmp #4
                bcs rel_in_area
                cmp #1
                bcs rel_in_repaces
                ;released in menu
                lda MouseInfo
                cmp #6
                bcc in_game_menu
                cmp #12
                bcc in_help_menu
                rts
in_help_menu    jmp ShowHelpMenu
in_game_menu    jmp ShowGameMenu
rel_in_repaces  lda MouseInfo
                cmp #20
                bcc clicked_in_rep
                ;released in aces
                lda bSelected
                bne sel_aces
                rts
sel_aces        jsr DropOnFoundation
                lda result
                beq +
                jsr Tirade
+               rts
                ;released in repository
clicked_in_rep  lda bSelected
                bne sel_rep
                ;not selected
                jsr MarkRepCard
                lda res; if 0 then no selection
                sta bSelected
                rts
sel_rep         lda #5
                sta modulo
                lda MouseInfo
                jsr Mod
                txa
                clc
                adc #8
                sta PileTo
                sta Action+1
                jsr ToReposTransfer
                lda result
                beq +
                jsr Tirade
+               rts
                ;released in pile area
rel_in_area     lda bSelected
                bne selected_area
                jsr MarkPile
                lda res; if 0 then no selection
                sta bSelected
                rts
selected_area   jsr ToPileTransfer
                lda result
                beq +
                jsr Tirade
+               rts
;============================================= OnMouseMove

OnMouseMove     lda GameMode
                beq MovInNormalMode
                bpl MovInMenuMode
                jmp MovInDlgMode
;----- In normal mode ------------------------
MovInNormalMode lda bFirePressed
                bne fire_is_pressed
                ;
                rts
fire_is_pressed rts
;----- In menu mode --------------------------
MovInMenuMode   jsr MouseToScr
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
;----- In dialog mode ------------------------
MovInDlgMode    lda bFirePressed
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
                cmp #DM_NEW
                beq prrel_newexit
                cmp #DM_EXIT
                beq prrel_newexit
                cmp #DM_WON
                beq prrel_won
                cmp #DM_TOOMANYCARDS
                beq prrel_about
                cmp #DM_THANKS
                beq prrel_about
                rts
prrel_about     jsr IsInTMCDlgBtn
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
;=============================================

