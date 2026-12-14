!zone MouseJoystickChoice

;MouseJoyChoice  ; Char set at $2800
;                lda $d018
;                and #%11110001
;                ora #%00001010
;                sta $d018

;                jsr $e544; clear screen
                
;                ldy #0
;                lda #1
;do_colors       sta COLOR_LOCATION,y
;                sta COLOR_LOCATION + 200,y
;                iny
;                cpy #200
;                bne do_colors
                
;new_choice      ldy #0
;                lda MouseOn
;                beq choice_joy

;choice_mouse    lda ChoiceMouse,y
;                sta SCREEN_LOCATION,y
;                lda ChoiceMouse + 200,y
;                sta SCREEN_LOCATION + 200,y
;                iny
;                cpy #200
;                bne choice_mouse
;                jmp input_get
                
;choice_joy      lda ChoiceJoy,y
;                sta SCREEN_LOCATION,y
;                lda ChoiceJoy + 200,y
;                sta SCREEN_LOCATION + 200,y
;                iny
;                cpy #200
;                bne choice_joy
                
;                lda #0
;                sta 198
;input_get       jsr $ffe4
;                beq input_get
;                cmp #13
;                beq ok
;                cmp #145
;                beq up
;                cmp #17
;                beq down
;                jmp input_get
;up              lda MouseOn
;                beq input_get
;                lda #0
;                sta MouseOn
;                jmp new_choice
;down            lda MouseOn
;                bne input_get
;                lda #1
;                sta MouseOn
;                jmp new_choice
;ok              rts

