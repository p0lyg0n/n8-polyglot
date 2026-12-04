; The cursor row's long name scrolls sideways after a second without input
; (names wider than the 29 tiles of a row): 1 character per 16 frames, a
; pause at the end, then back to the start. Any button puts the row back.

SCR_BUF  = $0620            ; the whole name as tiles (LFNBUF: free here)
SCR_MAX  = 64
; scr_t / scr_off / scr_len live in BSS (main.s): LFNBUF ($0600-$067F) is
; overwritten while a folder is read, which once left a stale scr_len there
SCR_W    = 29

; once per main-loop frame, right after poll_joy (in vblank)
scroll_tick:
    lda joy
    beq @idle
    lda scr_off             ; input: the row back as it was
    beq @reset
    lda sel
    sec
    sbc top
    sta tmp+3
    jsr draw_row
    jsr fix_scroll
@reset:
    lda #0
    sta scr_t
    sta scr_off
    sta scr_len
    rts
@idle:
    lda dcount
    bne :+
    rts
:
    inc scr_t
    bne :+
    dec scr_t               ; (stays at 255)
:   lda scr_t
    cmp #60
    bcc @r
    bne @run
    jsr scr_build           ; frame 60: the name as tiles
    jmp fix_scroll
@run:
    lda scr_len
    cmp #SCR_W + 1
    bcc @r                  ; fits the row
    lda scr_t
    and #15                 ; one character per 16 frames
    bne @r
    lda scr_off             ; at the start: wait until frame 144
    bne :+
    lda scr_t
    cmp #144
    bcc @r
:   lda scr_len             ; at the end: wait, then from the start
    sec
    sbc #SCR_W
    cmp scr_off
    bne @step
    lda scr_t
    cmp #240                ; (a multiple of 16: the gate above)
    bcc @r
    lda #0
    sta scr_off
    lda #61
    sta scr_t
    bne @draw
@step:
    inc scr_off
    lda #128                ; next step in 16 frames (scr_t never sticks at 255)
    sta scr_t
    lda scr_off
    sec                     ; reached the end: hold there
    sbc scr_len
    clc
    adc #SCR_W
    bne @draw
    lda #144                ; hold the end for 96 frames
    sta scr_t
@draw:
    lda sel
    sec
    sbc top
    clc
    adc #LIST_ROW
    ldx #2
    jsr gotoxy
    ldx scr_off
    ldy #SCR_W
@c: lda SCR_BUF,x
    sta PPUDATA
    inx
    dey
    bne @c
    jmp fix_scroll
@r: rts

; SCR_BUF = name of the selected record as tiles, glyphs loaded
scr_build:
    jsr sel_rec
    lda rec
    sta kc_p
    lda rec+1
    sta kc_p+1
    lda #0
    sta scr_len
    ldy #0
@l: lda (kc_p),y
    beq @end
    bmi @w
    iny
    jsr @put
    jmp @l
@w: iny
    jsr kc_dec
    bcs @end
    sty kc_t
    jsr kc_need
    jsr @put
    ldy kc_t
    jmp @l
@end:
    ldy #REC_ATTR
    lda (rec),y
    and #$10
    beq :+
    lda #'/'
    jsr @put
:   jmp kc_load
@put:
    ldx scr_len
    cpx #SCR_MAX
    bcs :+
    sta SCR_BUF,x
    inc scr_len
:   rts
