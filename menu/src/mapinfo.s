; "SUPPORTED MAPPERS" screen (Select on the help screen): the notice that
; this firmware is not made by Krikzz (rows 3-5), then what the card's
; /EDFC/MAPROUT.BIN routes to a core - the mapper numbers with an entry
; (7 per line, rows MI_ROW0.., at most MI_ROWS rows), then the FDS line
; (entry $FE). B or Select goes back. Without MAPROUT.BIN: the list shows
; the error (read_maprout's code, e.g. $44).

MI_COL  = 2
MI_ROW0 = 7
MI_ROWS = 17                ; rows 7-23 (119 numbers); FDS line at row 25
MI_PER  = 7

mi_f    = $061D             ; FDS entry ($FF: none) (LFNBUF: free here)

map_info:
    jsr vwait
    lda #0
    sta PPUMASK
    jsr kc_reset            ; glyphs of this screen first: the texts use
    lda #TG_M               ; SECBUF, which holds MAPROUT.BIN below
    jsr tx_group
    lda #T_V_YES
    jsr tx_group
    lda #T_V_NO
    jsr tx_group
    lda #T_K_BACK
    jsr tx_group
    jsr read_maprout        ; SECBUF = MAPROUT.BIN (loader.s)
    bcc @ok
    sta err
    jsr menu_gfx
    jmp redraw
@ok:
    jsr clear_screen
    ldx #0                  ; count the entries (mappers 0-253)
    ldy #0
@cnt:
    lda SECBUF,y
    cmp #$FF
    beq :+
    inx
:   iny
    cpy #$FE
    bne @cnt
    stx mi_n
    lda SECBUF+$FE
    sta mi_f
    lda #MI_ROW0
    sta tmp+3               ; row
    lda #0
    sta tmp+2               ; numbers in this row
    sta mi_i
    lda tmp+3
    ldx #MI_COL
    jsr gotoxy
@list:
    ldy mi_i
    lda SECBUF,y
    cmp #$FF
    beq @next
    lda tmp+3
    cmp #MI_ROW0 + MI_ROWS
    bcs @next               ; screen full
    lda mi_i
    jsr num3
    lda #' '
    sta PPUDATA
    inc tmp+2
    lda tmp+2
    cmp #MI_PER
    bne @next
    lda #0
    sta tmp+2
    inc tmp+3
    lda tmp+3
    ldx #MI_COL
    jsr gotoxy
@next:
    inc mi_i
    lda mi_i
    cmp #$FE
    bne @list
    lda mi_n                ; texts last (they use SECBUF)
    sta tx_num
    lda #0
    sta tx_num+1
    lda #1
    ldx #MI_COL
    jsr gotoxy
    lda #T_M_TITLE
    jsr txt
    lda #3
    ldx #MI_COL
    jsr gotoxy
    lda #T_M_NOTE1
    jsr txt
    lda #4
    ldx #MI_COL
    jsr gotoxy
    lda #T_M_NOTE2
    jsr txt
    lda #5
    ldx #MI_COL
    jsr gotoxy
    lda #T_M_NOTE3
    jsr txt
    lda #MI_ROW0 + MI_ROWS + 1
    ldx #MI_COL
    jsr gotoxy
    PRINT "FDS: "
    lda #T_V_NO
    ldx mi_f
    inx
    beq :+
    lda #T_V_YES
:   jsr txt
    lda #STATUS_ROW
    ldx #1
    jsr gotoxy
    lda #T_K_BACK
    jsr txt
    jsr show
@rel:                       ; all buttons released ...
    jsr vwait
    jsr read_joy
    lda joy
    bne @rel
@prs:                       ; ... then B or Select
    jsr vwait
    jsr read_joy
    lda joy
    and #BTN_B | BTN_SELECT
    beq @prs
    sta joy_prev            ; the press does not reach the list
    jsr menu_gfx
    jmp redraw

; A = 0..255, right-aligned in 3 characters (uses tmp, tmp+1, X)
num3:
    ldx #0
@h: cmp #100
    bcc @hd
    sbc #100
    inx
    bne @h
@hd:
    sta tmp
    txa
    beq @hs
    ora #'0'
    sta PPUDATA
    lda #1
    sta tmp+1               ; a digit was printed
    bne @t
@hs:
    lda #' '
    sta PPUDATA
    lda #0
    sta tmp+1
@t: lda tmp
    ldx #0
@tl:
    cmp #10
    bcc @td
    sbc #10
    inx
    bne @tl
@td:
    sta tmp
    txa
    bne @tp
    lda tmp+1
    bne @tz
    lda #' '
    sta PPUDATA
    jmp @u
@tz:
    lda #0
@tp:
    ora #'0'
    sta PPUDATA
@u: lda tmp
    ora #'0'
    sta PPUDATA
    rts
