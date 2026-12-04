; Help screen (Select alone in the list): the controls; Select again shows
; SUPPORTED MAPPERS (mapinfo.s), Start switches to the next language
; (lang.s), B goes back. Button names are not translated (left column,
; arrows are glyphs of FONT.BIN), what they do is (right column).

hl_i     = $061C            ; (LFNBUF: free here)
HL_COL   = 11               ; column of the texts after a button

help_screen:
    jsr vwait
    lda #0
    sta PPUMASK
    jsr kc_reset            ; the list's glyphs are drawn again afterwards
    jsr clear_screen
    ldx #0                  ; button column (columns 0-7) in light blue
@at:
    lda PPUSTATUS
    lda #$23
    sta PPUADDR
    lda hl_atr,x
    sta PPUADDR
    lda hl_atv,x
    sta PPUDATA
    sta PPUDATA
    inx
    cpx #5
    bne @at
    lda #TG_H               ; glyphs: texts, language name, arrows
    jsr txt_ptr
    jsr kc_want
    lda #T_LANG_NAME
    jsr txt_ptr
    jsr kc_want
    ldx #0
@k: stx hl_i
    jsr hl_key
    jsr kc_want
    ldx hl_i
    inx
    cpx #HL_N
    bne @k
    jsr kc_load
    lda #1
    sta tx_r
    lda #T_H_TITLE
    jsr txt_c
    ldx #0
@l: stx hl_i
    lda hl_row,x
    ldx #2
    jsr gotoxy
    ldx hl_i
    jsr hl_key              ; button
    ldx #0
    stx tx_cnt
    jsr tx_kcp
    jsr tx_out
    ldx hl_i
    lda hl_row,x
    ldx #HL_COL
    jsr gotoxy
    ldx hl_i
    lda hl_text,x
    jsr txt
    ldx hl_i
    inx
    cpx #HL_N
    bne @l
    lda #13                 ; how to add a favorite
    ldx #2
    jsr gotoxy
    lda #T_H_FAVHOW
    jsr txt
    lda #15                 ; sort order: A-Z
    ldx #2
    jsr gotoxy
    lda #T_H_SORTNOW
    jsr txt
    lda #' '
    sta PPUDATA
    jsr put_sortname
    lda #20                 ; START: LANGUAGE / <name> (n/total)
    ldx #2
    jsr gotoxy
    lda #<hk_st
    sta kc_p
    lda #>hk_st
    sta kc_p+1
    ldx #0
    stx tx_cnt
    jsr tx_kcp
    jsr tx_out
    lda #T_H_LANG
    jsr txt
    lda #21
    ldx #9
    jsr gotoxy
    lda #'<'
    sta PPUDATA
    lda #' '
    sta PPUDATA
    lda #T_LANG_NAME
    jsr txt
    lda #' '
    sta PPUDATA
    lda #'>'
    sta PPUDATA
    lda #23                 ; SELECT: SUPPORTED MAPPERS
    ldx #2
    jsr gotoxy
    lda #<hk_sel
    sta kc_p
    lda #>hk_sel
    sta kc_p+1
    ldx #0
    stx tx_cnt
    jsr tx_kcp
    jsr tx_out
    lda #T_H_MAPS
    jsr txt
    lda #27                 ; B: BACK
    ldx #2
    jsr gotoxy
    lda #'B'
    sta PPUDATA
    lda #':'
    sta PPUDATA
    lda #T_H_BACK
    jsr txt
    jsr show
@wait:
    jsr poll_joy
    lda joy_new
    and #BTN_START          ; next language, kept
    beq :+
    ldx lang
    inx
    cpx lang_n
    bcc @set
    ldx #0
@set:
    stx lang
    jsr lang_store
    jsr lang_set
    jmp help_screen
:   lda joy_new
    and #BTN_SELECT
    beq :+
    jmp map_info
:   lda joy_new
    and #BTN_B
    beq @wait
    jsr menu_gfx
    jmp redraw

; kc_p = button name X of the help rows
hl_key:
    lda hk_lo,x
    sta kc_p
    lda hk_hi,x
    sta kc_p+1
    rts

; "A-Z" / "Z-A" / "SD " for srt_mode at the PPU address
put_sortname:
    lda srt_mode
    asl
    clc
    adc srt_mode
    tax
    ldy #3
@c: lda sort_names,x
    sta PPUDATA
    inx
    dey
    bne @c
    rts
sort_names: .byte "A-ZZ-ASD "

HL_N = 7
hl_atr: .byte $C0, $C8, $D0, $E8, $F0     ; attribute rows 0-2, 5, 6
hl_atv: .byte $FF, $FF, $FF, $FF, $F0
hl_row:  .byte 3, 4, 5, 6, 7, 9, 10
hl_text: .byte T_H_MOVE, T_H_PAGE, T_H_OPEN, T_H_BACK, T_H_RECENT
         .byte T_H_JUMP, T_H_SORT
hk_lo:   .byte <hk_ud, <hk_lr, <hk_a, <hk_b, <hk_start, <hk_slr, <hk_sud
hk_hi:   .byte >hk_ud, >hk_lr, >hk_a, >hk_b, >hk_start, >hk_slr, >hk_sud
; arrows: U+2190-2193 = glyphs 21904-21907 ($D5, $90-$93)
hk_ud:  .byte $D5, $91, $D5, $93, 0
hk_lr:  .byte $D5, $90, $D5, $92, 0
hk_a:   .byte "A", 0
hk_b:   .byte "B", 0
hk_start: .byte "START", 0
hk_st:  .byte "START: ", 0
hk_slr: .byte "SEL+", $D5, $90, $D5, $92, 0
hk_sud: .byte "SEL+", $D5, $91, $D5, $93, 0
hk_sel: .byte "SELECT: ", 0
