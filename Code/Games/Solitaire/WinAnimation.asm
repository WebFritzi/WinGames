!zone WinAnimation
; Animation buffers reuse undo RAM only after winning. The game
; uses two bitmaps under BASIC/KERNAL; short mapped render sections mask IRQs
; and restore KERNAL visibility before keyboard/input processing.
; The normal character screen, charset and color RAM remain intact for the
; subsequent win dialog. Two complete pictures prevent live bitmap tearing.
*=$8000
WIN_SCREEN = $8c00
WIN_BITMAP = $a000
WIN_INK = $9000
WIN_MASK = $c000
WIN_FRAME_RAM = $8a00
WIN_SCREEN_BACK = $cc00
WIN_FRAME_RAM_BACK = $ca00
WIN_VIC_FRONT = $8000
WIN_VIC_BACK = $c000
WIN_BANK_FRONT = 1
WIN_BANK_BACK = 0
WIN_D018_FRONT = $38
WIN_D018_BACK = $38
WIN_BITMAP_XOR = $40
WIN_COLOR_XOR = $40
WIN_ROW_LO = $9900
WIN_ROW_HI = $9a00
WIN_COLOR_LO = $9b00
WIN_COLOR_HI = $9c00
WIN_FRAME_POINTERS = WIN_SCREEN+$3f8
WIN_BITMAP_BACK = WIN_BITMAP+$4000
; VIC bank 2 has character ROM at $9000..$9fff. Its visible matrix/sprites
; must stay below that window; the CPU can still use the window for caches.
WIN_FRAME_POINTERS_BACK = WIN_SCREEN_BACK+$3f8
WIN_SPEED = 9 ; Previously the fastest of the random horizontal speeds 6..9.
WIN_BOUNCE_SPEED = $e0 ; Fastest upward rebound (-32 quarter-pixels).

WinAnimation    jsr WinBegin
                jsr WinWaitRelease
                lda #12
                sta WinRank
                lda #0
                sta WinSuit
                sta WinCardsDone
win_next_card   ldx WinSuit
                lda WinSuitBase,x
                clc
                adc WinRank
                sta WinCard
                jsr WinBuildCard
                jsr WinLaunch
win_frame       jsr WinDrawFrame
                jsr WinAbortRequested
                bcs win_finish
                jsr WinStep
                bcc win_frame

                lda #0
                sta VIC+21
                inc WinCardsDone
                inc WinSuit
                lda WinSuit
                cmp #4
                bcc win_next_card
                lda #0
                sta WinSuit
                dec WinRank
                bpl win_next_card
                lda #40
                sta WinDelay
win_final_frame jsr WinWaitFrame
                jsr WinAbortRequested
                bcs win_finish
                dec WinDelay
                bne win_final_frame
win_finish      lda #0
                sta VIC+21
                jsr WinWaitRelease
                jmp WinEnd

WinBegin
                php
                sei
                lda $01
                sta WinSavedCpuPort
                lda #<HostedAnimationNmi
                sta $fffa
                lda #>HostedAnimationNmi
                sta $fffb
                lda #$35; RAM under BASIC/KERNAL, I/O on; IRQs stay masked
                sta $01
                lda #1
                sta WinAnimActive
                jsr ResetUndo
                jsr Random
                ora #1 ; The animation's LFSR must start with a nonzero seed.
                sta WinSeed
                lda #0
                sta TimerOn
                sta RattleSoundOn
                lda VIC+17
                and #$7f
                sta WinSavedD011
                lda VIC+22
                sta WinSavedD016
                lda VIC+24
                sta WinSavedD018
                lda VIC+21
                sta WinSavedSprites
                lda $dd00
                sta WinSavedBank
                lda $dd02
                sta WinSavedDDR
                lda VIC+33
                and #15
                sta WinBackground
                jsr WinConvertScreen
                jsr WinBuildRows
                jsr WinPrepareFrame
                jsr WinPrepareBackBuffer
                ; Prepare the bitmap while the original screen stays visible.
                ; Switch all VIC settings together above the visible picture.
                php
                sei
                jsr WinWaitFrame
                lda #0
                sta VIC+21
                lda WinSavedDDR
                ora #3
                sta $dd02
                lda WinSavedBank
                and #$fc
                ora #WIN_BANK_FRONT
                sta $dd00
                lda #WIN_D018_FRONT
                sta VIC+24
                lda WinSavedD016
                and #$ef
                sta VIC+22
                lda WinSavedD011
                and #$0f
                ora #$30
                sta VIC+17
                lda #0
                sta VIC+23 ; No sprite expansion, multicolor or background priority.
                sta VIC+27
                sta VIC+28
                sta VIC+29
                ldx #3
win_frame_black sta VIC+39,x
                dex
                bpl win_frame_black
                plp
                lda WinSavedCpuPort
                sta $01
                plp
                rts

WinEnd          php
                sei
                jsr WinWaitFrame
                lda #0
                sta VIC+21
                jsr WinRestoreFrame
                lda WinSavedCpuPort
                sta $01
                lda WinSavedD011
                sta VIC+17
                lda WinSavedBank
                sta $dd00
                lda WinSavedDDR
                sta $dd02
                lda WinSavedD018
                sta VIC+24
                lda WinSavedD016
                sta VIC+22
                lda WinSavedSprites
                sta VIC+21
                lda #0
                sta dc_counter
                sta dc_counter_joy
                sta block_release
                sta bDblClk
                sta bLBtnPress
                sta bLBtnRelease
                sta bMoved
                sta bFirePressed
                sta IsLBtnPressed
                sta 198
                sta WinAnimActive
                lda #1
                sta ProcessDblClk
                plp
                rts

; Only the live card gets a frame; these sprite bits never enter the bitmap.
; Four 16x20 quarters cover the 32x40 white face at card offset (4,4).
WinPrepareFrame ldx #0
win_frame_copy  lda WinFrameData,x
                sta WIN_FRAME_RAM,x
                sta WIN_FRAME_RAM_BACK,x
                inx
                bne win_frame_copy
                ldx #16
win_frame_save_pos
                lda VIC,x
                sta WinSavedSpritePos,x
                dex
                bpl win_frame_save_pos
                ldx #3
win_frame_save_mode
                ldy WinFrameModeRegisters,x
                lda VIC,y
                sta WinSavedSpriteModes,x
                lda VIC+39,x
                sta WinSavedSpriteColors,x
                txa
                clc
                adc #(WIN_FRAME_RAM-WIN_VIC_FRONT)/64
                sta WIN_FRAME_POINTERS,x
                dex
                bpl win_frame_save_mode
                rts

; Clone the other complete picture. Render sections already select RAM
; under both ROMs.
WinPrepareBackBuffer

                lda #0
                sta WinDisplayOffset
                sta WinRenderOffset
                sta WinRenderColorOffset
                sta WinFramesSincePresent
                sta WinRasterHigh
                lda #>WIN_BITMAP
                sta win_clone_read+2
                lda #>WIN_BITMAP_BACK
                sta win_clone_write+2
                ldx #31
                jsr WinClonePages
                ; Copy exactly 8000 bitmap bytes; leave RAM NMI vectors intact.
                ldy #63
-               lda WIN_BITMAP+31*256,y
                sta WIN_BITMAP_BACK+31*256,y
                dey
                bpl -
                lda #>WIN_SCREEN
                sta win_clone_read+2
                lda #>WIN_SCREEN_BACK
                sta win_clone_write+2
                ldx #4
                jsr WinClonePages
                ldx #3
win_back_pointers
                txa
                clc
                adc #(WIN_FRAME_RAM_BACK-WIN_VIC_BACK)/64
                sta WIN_FRAME_POINTERS_BACK,x
                dex
                bpl win_back_pointers
                rts
WinClonePages   ldy #0
win_clone_read  lda WIN_BITMAP,y
win_clone_write sta WIN_BITMAP_BACK,y
                iny
                bne win_clone_read
                inc win_clone_read+2
                inc win_clone_write+2
                dex
                bne WinClonePages
                rts

; Draw out of sight, then present the complete bitmap AND its sprite frame
; together at raster line zero. Never modify the currently displayed bitmap.
WinDrawFrame
                php
                sei
                lda $01
                pha
                lda #$35
                sta $01
                jsr HostedDrawFrame
                pla
                sta $01
                plp
                rts
HostedDrawFrame
                lda WinDisplayOffset
                eor #$40
                sta WinRenderOffset
                beq win_render_colors
                lda #>(WIN_SCREEN_BACK-WIN_SCREEN)
win_render_colors
                sta WinRenderColorOffset
                jsr WinStamp
                php
                sei
                jsr WinCountRaster
                jsr WinWaitFrame
                ; Fast clipped steps must not accelerate at the screen edge.
                ; A normal step takes two PAL frames; wait out a shorter one.
                lda WinFramesSincePresent
                bne win_present_ready
                jsr WinWaitFrame
win_present_ready
                jsr WinUpdateFrame
                lda WinRenderOffset
                sta WinDisplayOffset
                beq win_present_bank1
                lda WinSavedBank
                and #$fc
                ora #WIN_BANK_BACK
                tax
                lda #WIN_D018_BACK
                sta VIC+24
                stx $dd00
                jmp win_present_done
win_present_bank1
                lda WinSavedBank
                and #$fc
                ora #WIN_BANK_FRONT
                sta $dd00
                lda #WIN_D018_FRONT
                sta VIC+24
win_present_done
                lda #0
                sta WinFramesSincePresent
                sta WinRasterHigh
                plp
                ; Bring the now hidden old picture up to date. Copy only the
                ; changed character cells, preserving every earlier trail.
                jmp WinSyncBuffers

WinSyncBuffers  lda WinColumn
                bpl win_sync_first
                lda #0
win_sync_first  sta WinSyncFirst
                lda WinColumn
                clc
                adc #6
                cmp #40
                bcc win_sync_last
                lda #40
win_sync_last   sec
                sbc WinSyncFirst
                sta WinSyncColumns
                lda WinStampTop
                and #$f8
                sta WinSyncRow
                lda #6
                sta WinSyncRows
                lda WinStampTop
                and #7
                beq win_sync_row
                inc WinSyncRows
win_sync_row    jsr WinCountRaster
                ldy WinSyncRow
                ldx #0
                lda WinSyncFirst
                asl
                asl
                asl
                bcc win_sync_bitmap_low
                inx
win_sync_bitmap_low
                clc
                adc WIN_ROW_LO,y
                sta win_sync_read+1
                sta win_sync_write+1
                txa
                adc WIN_ROW_HI,y
                clc
                adc WinDisplayOffset
                sta win_sync_read+2
                eor #WIN_BITMAP_XOR
                sta win_sync_write+2
                lda WinSyncColumns
                asl
                asl
                asl
                sta WinSyncCount
                jsr WinSyncCopy
                ldy WinSyncRow
                lda WinSyncFirst
                clc
                adc WIN_COLOR_LO,y
                sta win_sync_read+1
                sta win_sync_write+1
                lda WIN_COLOR_HI,y
                adc #0
                clc
                adc WinRenderColorOffset
                sta win_sync_read+2
                eor #WIN_COLOR_XOR
                sta win_sync_write+2
                lda WinSyncColumns
                sta WinSyncCount
                jsr WinSyncCopy
                lda WinSyncRow
                clc
                adc #8
                sta WinSyncRow
                dec WinSyncRows
                bne win_sync_row
                rts
WinSyncCopy     ldy #0
win_sync_read   lda WIN_BITMAP,y
win_sync_write  sta WIN_BITMAP_BACK,y
                iny
                cpy WinSyncCount
                bne win_sync_read
                rts

WinRestoreFrame ldx #16
win_frame_restore_pos
                lda WinSavedSpritePos,x
                sta VIC,x
                dex
                bpl win_frame_restore_pos
                ldx #3
win_frame_restore_mode
                ldy WinFrameModeRegisters,x
                lda WinSavedSpriteModes,x
                sta VIC,y
                lda WinSavedSpriteColors,x
                sta VIC+39,x
                dex
                bpl win_frame_restore_mode
                rts

; Called just above the visible frame, at the same unrounded pixel position
; as the bitmap stamp. Include the VIC origin (24,50) and face inset (4,4).
WinUpdateFrame  lda WinX
                clc
                adc #28
                sta VIC
                sta VIC+4
                lda WinX+1
                adc #0
                and #1
                beq win_frame_left_low
                lda #5
win_frame_left_low
                sta WinFrameMSB
                lda WinX
                clc
                adc #44
                sta VIC+2
                sta VIC+6
                lda WinX+1
                adc #0
                and #1
                beq win_frame_right_low
                lda #10
win_frame_right_low
                ora WinFrameMSB
                sta VIC+16
                lda WinY+1
                and #3
                asl
                asl
                asl
                asl
                asl
                asl
                sta WinFrameY
                lda WinY
                lsr
                lsr
                ora WinFrameY
                clc
                adc #54
                sta VIC+1
                sta VIC+3
                clc
                adc #20
                sta VIC+5
                sta VIC+7
                lda #15
                sta VIC+21
                rts

; Convert the normal character picture to an equivalent hires bitmap once.
WinConvertScreen
                lda #<SCRMEM
                sta $fb
                lda #>SCRMEM
                sta $fc
                lda #0
                sta $02
                sta $04
                sta $06
                lda #$d8
                sta $03
                lda #>WIN_BITMAP
                sta $05
                lda #>WIN_SCREEN
                sta $07
                lda #<1000
                sta WinCount
                lda #>1000
                sta WinCount+1
win_convert_cell
                ldy #0
                lda ($fb),y
                jsr WinGlyphPointer
                ldy #7
win_convert_glyph
                lda ($08),y
                sta ($04),y
                dey
                bpl win_convert_glyph
                ldy #0
                lda ($02),y
                asl
                asl
                asl
                asl
                ora WinBackground
                sta ($06),y
                inc $fb
                bne win_convert_color
                inc $fc
win_convert_color
                inc $02
                bne win_convert_matrix
                inc $03
win_convert_matrix
                inc $06
                bne win_convert_bitmap
                inc $07
win_convert_bitmap
                lda $04
                clc
                adc #8
                sta $04
                bcc win_convert_count
                inc $05
win_convert_count
                lda WinCount
                bne win_convert_low
                dec WinCount+1
win_convert_low dec WinCount
                lda WinCount
                ora WinCount+1
                beq win_converted
                jmp win_convert_cell
win_converted   rts

; A = character code -> pointer to its eight font bytes in $08/$09.
WinGlyphPointer ldx #0
                stx $09
                asl
                rol $09
                asl
                rol $09
                asl
                rol $09
                sta $08
                lda $09
                clc
                adc #>GAME_CHARSET
                sta $09
                rts

WinBuildRows    lda #0
                sta $fb
                sta $02
                lda #>WIN_BITMAP
                sta $fc
                lda #>WIN_SCREEN
                sta $03
                ldx #0
win_table_row   lda $fb
                sta WIN_ROW_LO,x
                lda $fc
                sta WIN_ROW_HI,x
                lda $02
                sta WIN_COLOR_LO,x
                lda $03
                sta WIN_COLOR_HI,x
                inc $fb
                bne win_table_boundary
                inc $fc
win_table_boundary
                txa
                and #7
                cmp #7
                bne win_table_next
                lda $fb
                clc
                adc #<312
                sta $fb
                lda $fc
                adc #>312
                sta $fc
                lda $02
                clc
                adc #40
                sta $02
                bcc win_table_next
                inc $03
win_table_next  inx
                cpx #200
                bcc win_table_row
                rts

; Reuse the game's card-face drawing and cache eight horizontal pixel phases.
; The mask covers only the rounded white card; pixels outside it survive.
WinBuildCard    jsr ClearDB
                lda #CL_DARKGREEN
                sta MapColor
                lda #0
                sta is_ud
                sta yPosDB
                lda WinCard
                sta UpperCard
                jsr DrawTopCardDB
                lda #0
                ldx #0
win_clear_cache sta WIN_INK,x
                sta WIN_MASK,x
                inx
                bne win_clear_cache
                ldx #31
win_clear_tail  sta WIN_INK+256,x
                sta WIN_MASK+256,x
                dex
                bpl win_clear_tail
                lda #0
                sta $fd
                sta $02
                sta WinCell
                sta WinCellColumn
                lda #>WIN_INK
                sta $fe
                lda #>WIN_MASK
                sta $03
win_cache_cell  ldx WinCell
                lda DBScrMap,x
                jsr WinGlyphPointer
                ldx WinCell
                lda DBColMap,x
                sta WinCellColor
                lda #0
                sta WinGlyphRow
                sta WinCacheOffset
win_cache_pixel ldy WinGlyphRow
                lda ($08),y
                ldx WinCellColor
                cpx #CL_DARKGREEN
                bne win_cache_ink
                eor #$ff
                sta WinPixelMask
                lda #0
                beq win_cache_store
win_cache_ink   ldx #$ff
                stx WinPixelMask
win_cache_store ldy WinCacheOffset
                sta ($fd),y
                lda WinPixelMask
                sta ($02),y
                lda WinCacheOffset
                clc
                adc #6
                sta WinCacheOffset
                inc WinGlyphRow
                lda WinGlyphRow
                cmp #8
                bcc win_cache_pixel
                lda #1
                inc WinCellColumn
                ldx WinCellColumn
                cpx #5
                bcc win_cache_advance
                lda #0
                sta WinCellColumn
                lda #44
win_cache_advance
                clc
                adc $fd
                sta $fd
                sta $02
                bcc win_cache_next
                inc $fe
                inc $03
win_cache_next  inc WinCell
                lda WinCell
                cmp #30
                bcc win_cache_cell
                lda #<WIN_INK
                sta $fb
                lda #>WIN_INK
                sta $fc
                jsr WinBuildPhases
                lda #<WIN_MASK
                sta $fb
                lda #>WIN_MASK
                sta $fc
                jmp WinBuildPhases

WinBuildPhases  lda #7
                sta WinPhaseCount
win_phase       lda $fb
                clc
                adc #$20
                sta $fd
                lda $fc
                adc #1
                sta $fe
                lda #48
                sta WinRowsLeft
win_phase_row   ldy #0
                lda ($fb),y
                lsr
                sta ($fd),y
                ldx #5
win_phase_byte  iny
                lda ($fb),y
                ror
                sta ($fd),y
                dex
                bne win_phase_byte
                lda $fb
                clc
                adc #6
                sta $fb
                bcc win_phase_dest
                inc $fc
win_phase_dest  lda $fd
                clc
                adc #6
                sta $fd
                bcc win_phase_row_done
                inc $fe
win_phase_row_done
                dec WinRowsLeft
                bne win_phase_row
                dec WinPhaseCount
                bne win_phase
                rts

WinLaunch       lda #<280
                sta WinX
                lda #>280
                sta WinX+1
                lda WinSuit
                asl
                asl
                asl
                asl
                asl
                asl
                clc
                adc #32
                sta WinY
                lda #0
                sta WinY+1
                sta WinFramesSincePresent
                lda VIC+17
                and #$80
                sta WinRasterHigh
                lda #WIN_SPEED
                sta WinSpeed
                jsr WinRandomSlope
                asl
                asl
                clc
                adc #4 ; Sixteen equally likely fall speeds: 4,8,...,64 quarter-pixels.
                sta WinVelocity
                lda WinSuit
                and #2
                asl
                asl
                asl
                asl
                ora #CL_WHITE
                sta WinInkColor
                rts

; Maximal-period 8-bit LFSR. Accept states 16..255 so each low nibble
; occurs exactly fifteen times per cycle, without bias toward shallow arcs.
WinRandomSlope  lda WinSeed
                asl
                bcc win_random_next
                eor #$1d
win_random_next sta WinSeed
                cmp #16
                bcc WinRandomSlope
                and #15
                rts

; Quarter-pixel vertical physics with gravity and floor bounce.
; Carry set once the entire card has left the left edge.
WinStep         lda WinX
                sec
                sbc WinSpeed
                sta WinX
                lda WinX+1
                sbc #0
                sta WinX+1
                bpl win_vertical
                lda WinX
                cmp #217
                bcs win_vertical
                sec
                rts
win_vertical    lda WinVelocity
                clc
                adc #2
                sta WinVelocity
                ldx #0
                cmp #$80
                bcc win_velocity_sign
                dex
win_velocity_sign
                clc
                adc WinY
                sta WinY
                txa
                adc WinY+1
                sta WinY+1
                cmp #>608
                bcc win_step_done
                bne win_bounce
                lda WinY
                cmp #<608
                bcc win_step_done
win_bounce      lda #<608
                sta WinY
                lda #>608
                sta WinY+1
                lda #WIN_BOUNCE_SPEED
                sta WinVelocity
win_step_done   clc
                rts

; Stamp the new card and its white edge fragments, without redrawing the board.
; Before changing a cell's ink color, clear it to white. This makes any pixels
; outside the card in that cell white instead of recoloring them red or black.
; Clip both sides before touching bitmap memory.
WinStamp        lda WinX
                and #7
                sta WinPhase
                asl
                asl
                asl
                asl
                asl
                clc
                adc #24 ; Skip the four fully transparent top rows.
                sta win_read_ink+1
                sta win_read_mask+1
                sta win_white_mask+1
                lda WinPhase
                clc
                adc #>WIN_INK
                sta win_read_ink+2
                lda WinPhase
                clc
                adc #>WIN_MASK
                sta win_read_mask+2
                sta win_white_mask+2
                lda WinX+1
                lsr
                lda WinX
                ror
                lsr
                lsr
                sta WinColumn
                lda WinX+1
                bpl win_column_ready
                lda WinColumn
                ora #$e0
                sta WinColumn
win_column_ready
                ; Clip the six cached bytes once per card, not per pixel row.
                lda #0
                sta WinDrawFirst
                lda #6
                sta WinDrawEnd
                lda WinColumn
                bpl win_clip_right
                eor #$ff
                clc
                adc #1
                sta WinDrawFirst
                jmp win_color_columns
win_clip_right  cmp #35
                bcc win_color_columns
                lda #40
                sec
                sbc WinColumn
                sta WinDrawEnd
win_color_columns
                ldx #5
win_color_column
                txa
                clc
                adc WinColumn
                sta WinColorColumns,x
                dex
                bpl win_color_column
                lda WinY+1
                and #3
                asl
                asl
                asl
                asl
                asl
                asl
                sta WinRenderY
                lda WinY
                lsr
                lsr
                ora WinRenderY
                sta WinRenderY
                sta WinStampTop
                clc
                adc #4
                sta WinRenderY
                jsr WinWhitenEdges
                lda #40 ; The rounded white face occupies source rows 4..43.
                sta WinRowsLeft
win_stamp_row   jsr WinCountRaster
                ldx WinRenderY
                lda WIN_ROW_LO,x
                sta $fd
                lda WIN_ROW_HI,x
                clc
                adc WinRenderOffset
                sta $fe
                lda WIN_COLOR_LO,x
                sta $04
                lda WIN_COLOR_HI,x
                clc
                adc WinRenderColorOffset
                sta $05
                lda WinColumn
                bmi win_stamp_left
                ldx #0
                asl
                asl
                asl
                bcc win_stamp_offset
                inx
win_stamp_offset
                clc
                adc $fd
                sta $fd
                txa
                adc $fe
                sta $fe
win_stamp_left  ldy #0
                ldx WinDrawFirst
win_stamp_byte
win_read_ink    lda WIN_INK,x
                beq win_stamp_white
                sta WinPixelInk
win_read_mask   lda WIN_MASK,x
                eor #$ff
                and ($fd),y
                ora WinPixelInk
                sta ($fd),y
                tya
                pha
                ldy WinColorColumns,x
                lda WinInkColor
                sta ($04),y
                pla
                tay
                jmp win_stamp_advance
win_stamp_white
win_white_mask  lda WIN_MASK,x
                eor #$ff
                and ($fd),y
                sta ($fd),y
win_stamp_advance
                tya
                clc
                adc #8
                tay
                inx
                cpx WinDrawEnd
                bcc win_stamp_byte
                lda win_read_ink+1
                clc
                adc #6
                sta win_read_ink+1
                bcc win_stamp_mask
                inc win_read_ink+2
win_stamp_mask  lda win_read_mask+1
                clc
                adc #6
                sta win_read_mask+1
                sta win_white_mask+1
                bcc win_stamp_next_row
                inc win_read_mask+2
                inc win_white_mask+2
win_stamp_next_row
                inc WinRenderY
                dec WinRowsLeft
                beq win_stamped
                jmp win_stamp_row
win_stamped     rts

; White is the low-nibble/background color in both bitmap buffers. Clear each
; destination cell containing new ink once, BEFORE drawing any rank/suit bits.
; Full-cell clears also cover fragments above/below the rounded card mask.
; DrawSuitValDB places all colored glyphs in source rows 8..15 and 32..39;
; inspect those two bands rather than walking 32 empty rows each frame.
WinWhitenEdges  lda win_read_ink+1
                clc
                adc #24 ; The drawing pointer already starts at source row 4.
                sta win_edge_ink+1
                lda win_read_ink+2
                adc #0
                sta win_edge_ink+2
                lda WinStampTop
                clc
                adc #8
                sta WinEdgeRow
                lda #0
                sta WinEdgeSeen
                lda #2
                sta WinEdgeBands
                lda #8
                sta WinRowsLeft
win_edge_row    jsr WinCountRaster
                lda WinEdgeRow
                and #$f8
                tax
                lda WIN_ROW_LO,x
                sta $fd
                lda WIN_ROW_HI,x
                clc
                adc WinRenderOffset
                sta $fe
                lda WinColumn
                bmi win_edge_left
                ldx #0
                asl
                asl
                asl
                bcc win_edge_offset
                inx
win_edge_offset clc
                adc $fd
                sta $fd
                txa
                adc $fe
                sta $fe
win_edge_left   lda WinColumn
                sta WinEdgeColumn
                ldy #0
                ldx #0
win_edge_byte   lda WinEdgeColumn
                cmp #40
                bcs win_edge_skip
win_edge_ink    lda WIN_INK,x
                beq win_edge_advance
                lda WinEdgeSeen
                and WinEdgeBits,x
                bne win_edge_advance
                lda WinEdgeSeen
                ora WinEdgeBits,x
                sta WinEdgeSeen
                sty WinEdgeSavedY
                lda #0
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                iny
                sta ($fd),y
                ldy WinEdgeSavedY
win_edge_advance
                tya
                clc
                adc #8
                tay
win_edge_skip   inc WinEdgeColumn
                inx
                cpx #6
                bcc win_edge_byte
                lda win_edge_ink+1
                clc
                adc #6
                sta win_edge_ink+1
                bcc win_edge_next_row
                inc win_edge_ink+2
win_edge_next_row
                inc WinEdgeRow
                lda WinEdgeRow
                and #7
                bne win_edge_count
                sta WinEdgeSeen
win_edge_count  dec WinRowsLeft
                beq win_edge_next_band
                jmp win_edge_row
win_edge_next_band
                dec WinEdgeBands
                beq win_edges_done
                lda win_edge_ink+1
                clc
                adc #96 ; Source row 16 -> source row 32.
                sta win_edge_ink+1
                bcc win_edge_band_y
                inc win_edge_ink+2
win_edge_band_y lda WinEdgeRow
                clc
                adc #16
                sta WinEdgeRow
                lda #0
                sta WinEdgeSeen
                lda #8
                sta WinRowsLeft
                jmp win_edge_row
win_edges_done
                rts

; Sample between short row operations, so no complete raster wrap is missed.
; This keeps a fixed two-frame cadence without taking over CIA/VIC interrupts.
; A/flags are scratch at each call site; X and Y remain intact.
WinCountRaster  lda VIC+17
                and #$80
                cmp WinRasterHigh
                beq win_raster_counted
                sta WinRasterHigh
                cmp #0
                bne win_raster_counted
                inc WinFramesSincePresent
win_raster_counted
                rts

WinWaitFrame    lda VIC+17
                bpl WinWaitFrame
win_wait_top    lda VIC+17
                bmi win_wait_top
                rts
; A mouse click on port 1 can also queue SPACE in the KERNAL keyboard scan.
; Discard the triggering input until fire has been released for two frames.
; The same barrier prevents an abort click from reaching the win dialog.
WinWaitRelease  lda #2
                sta WinReleaseFrames
win_release_frame
                jsr WinWaitFrame
                lda #0
                sta 198
                jsr WinReadFire
                beq WinWaitRelease
                dec WinReleaseFrames
                bne win_release_frame
                rts
WinAbortRequested
                jsr $ffe4
                bne win_abort
                jsr WinReadFire
                beq win_abort
                clc
                rts
win_abort       sec
                rts

; Read physical fire inputs independently of the KERNAL's keyboard-row latch.
; Temporarily making both ports inputs removes driven-low keyboard rows.
; Preserve the data latches and DDRs, including when a button is held down.
WinReadFire     php
                sei
                ldx $dc02
                ldy $dc03
                lda #0
                sta $dc02
                sta $dc03
                lda $dc00
                and $dc01
                sta WinFireSample
                stx $dc02
                sty $dc03
                plp
                lda WinFireSample
                and #$10
                rts

HostedAnimationNmi
                rti
HostedAnimationCodeEnd = *
!if * > WIN_FRAME_RAM { !error "Animation code overlaps its sprite frames" }
*=$4c01; $4c00 is the launcher's compatibility input flag
WinAnimActive   !byte 0
WinSavedD011    !byte 0
WinSavedD016    !byte 0
WinSavedD018    !byte 0
WinSavedSprites !byte 0
WinSavedBank    !byte 0
WinSavedDDR     !byte 0
WinBackground   !byte 0
WinCardsDone    !byte 0
WinCard         !byte 0
WinRank         !byte 0
WinSuit         !byte 0
WinSuitBase     !byte 0,13,26,39
WinX            !word 0
WinY            !word 0
WinVelocity     !byte 0
WinSpeed        !byte 0
WinSeed         !byte 1
WinInkColor     !byte 0
WinDelay        !byte 0
WinReleaseFrames !byte 0
WinFireSample   !byte 0
WinCount        !word 0
WinCell         !byte 0
WinCellColumn   !byte 0
WinCellColor    !byte 0
WinGlyphRow     !byte 0
WinCacheOffset  !byte 0
WinPixelMask    !byte 0
WinPixelInk     !byte 0
WinPhaseCount   !byte 0
WinRowsLeft     !byte 0
WinPhase        !byte 0
WinColumn       !byte 0
WinDrawFirst    !byte 0
WinDrawEnd      !byte 0
WinColorColumns !fill 6,0
WinRenderY      !byte 0
WinEdgeRow      !byte 0
WinEdgeColumn   !byte 0
WinEdgeSeen     !byte 0
WinEdgeSavedY   !byte 0
WinEdgeBands    !byte 0
WinEdgeBits     !byte 1,2,4,8,16,32
WinStampTop     !byte 0
WinSavedCpuPort !byte 0
WinDisplayOffset !byte 0
WinRenderOffset !byte 0
WinRenderColorOffset !byte 0
WinSyncFirst    !byte 0
WinSyncColumns  !byte 0
WinSyncRow      !byte 0
WinSyncRows     !byte 0
WinSyncCount    !byte 0
WinFramesSincePresent !byte 0
WinRasterHigh   !byte 0
WinFrameMSB     !byte 0
WinFrameY       !byte 0
WinFrameModeRegisters !byte 23,27,28,29
WinSavedSpritePos !fill 17,0
WinSavedSpriteModes !fill 4,0
WinSavedSpriteColors !fill 4,0

; One pixel INSIDE the rounded white face, with no doubled seam between tiles.
WinFrameData
!byte $7f,$ff,0
!for frame_row,1,19 {
    !byte $80,0,0
}
!fill 4,0 ; Transparent 21st row and unused byte of each sprite.
!byte $ff,$fe,0
!for frame_row,1,19 {
    !byte 0,1,0
}
!fill 4,0
!for frame_row,1,19 {
    !byte $80,0,0
}
!byte $7f,$ff,0
!fill 4,0
!for frame_row,1,19 {
    !byte 0,1,0
}
!byte $ff,$fe,0
!fill 4,0
