!zone MenuActions
GM_Actions      lda ClickedMenuIndex
                cmp #GM_MI_NEW
                beq ACTION_NEW
                cmp #GM_MI_UNDO
                beq ACTION_UNDO
                cmp #GM_MI_STATS
                beq ACTION_STATS
                cmp #GM_MI_EXIT
                beq ACTION_EXIT
ACTION_NEW      jsr ShowRUSureDlg
                lda #DM_NEW
                sta DialogMode
                rts
ACTION_UNDO     jsr DoUndo
                rts
ACTION_STATS    jsr ShowStatsDlg
                rts
ACTION_EXIT     jsr ShowRUSureDlg
                lda #DM_EXIT
                sta DialogMode
                rts
HM_Actions      lda ClickedMenuIndex
                cmp #HM_MI_HELP
                beq ACTION_HELP
                cmp #HM_MI_ABOUT
                beq ACTION_ABOUT
ACTION_HELP     lda #0
                sta TimerOn
                jsr ShowInstrDlg
                rts
ACTION_ABOUT    jsr ShowAboutDlg
                rts

;=============================================
