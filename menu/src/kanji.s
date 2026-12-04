; Japanese file names: 8x8 Misaki glyphs read from /EDFC/FONT.BIN
;
; Name encoding (LIST records, namebuf, sv_name, the last-game record):
; a byte $20-$7E is ASCII; a byte $80-$DB starts a 2-byte character,
; glyph g = (b1 & $7F) << 8 | b2 of FONT.BIN (tools/mk_jfont.py, 8 bytes
; per glyph): g 0-255 = U+3000-30FF, 256-511 = U+FF00-FFFF, 512-21503 =
; U+4E00-9FFF, 21504-23295 = U+2000-26FF, 23296-23551 = U+0000-00FF
; (U+00A0-00FF used). Halfwidth katakana are stored as fullwidth, combining
; dakuten are composed. Other characters become '?'. The second byte is
; never 0: a glyph with low byte 0 (U+3000, U+4E00 ...) is $DC, block + 1.
;
; CHR cache: glyphs are written to free BG tiles $01-$1F and $A0-$FF (the
; popup's box font is only the characters it needs, $80-$91). A 128-slot
; hash table (glyph -> slot, slot -> tile) says which glyph is where.
; kc_page translates the visible list rows into tile rows (SRAM page 9,
; KC_ROWS) and loads missing glyphs; draw_row only copies those rows.

KC_LO    = $0300            ; slot: glyph low byte
KC_HI    = $0380            ; slot: glyph high byte, $FF = empty, $FE =
                            ; reserved ($0300-$03FF: RAM code area, free
                            ; while the menu runs)
KC_WAIT  = $06D0            ; 16 bytes: bit per slot, 1 = not loaded yet
LFNBUF   = $0600            ; UTF-16 long name (63 chars max)
KC_ROW   = $0680            ; one translated row (29 tiles)
KC_STG   = $06A0            ; glyph staging: KC_STGN x 8 bytes
KC_STGN  = 6               ; (KC_STG $06A0-$06CF)
KC_STGT  = $06E0            ; staging: tile numbers
kc_cnt   = $06E8            ; slots in use
kc_over  = $06E9            ; 1 = a glyph found no free slot
kc_s     = $06EA            ; 2: FONT.BIN sector being loaded
kc_i     = $06EC
kc_v     = $06ED            ; visible row
kc_try   = $06EE
in_dl    = $06EF            ; 1 = dir_load is running (lfn_part)
kc_o     = $06F0            ; staged glyphs / row output position
kc_t     = $06F1            ; 2
kc_g     = $06F3            ; 2: glyph (lo, hi)
kc_n     = $06F5
kc_j     = $06F6
kc_r     = $06F7
kc_c     = $06F8
kc_w     = $06F9
lfn_end  = $06FA            ; LFNBUF bytes of the current long name
kc_wx    = $06E6            ; kc_wtst / kc_wset / kc_wclr: saved X

KC_MAX   = 120              ; slots used at most (the hash needs empty ones)
KC_RSV   = 31               ; slot without a tile ($20 is the space)
KC_ROWS  = $7000            ; SRAM page WIN_PAGE: 24 rows x 32
KC_C0    = $7800            ; SRAM page WIN_PAGE: FONT.BIN clusters, 4 x 128
KC_C1    = $7880
KC_C2    = $7900
KC_C3    = $7980
KC_NCLS  = $7A00            ; number of clusters in the table
KC_W     = 29
KC_HANGUL = $DD             ; 3-byte Hangul; $DE-$E0 U+03/04/01xx
KC_LEAD0 = $DC              ; lead of glyphs with low byte 0               ; tiles per list row after the cursor

; empty cache (the font upload overwrote the tiles)
kc_reset:
    ldx #127
    lda #$FF
@l: sta KC_HI,x
    dex
    bpl @l
    ldx #15
    lda #0
@w: sta KC_WAIT,x
    dex
    bpl @w
    lda #$FE                ; reserved: matches no glyph (glyphs < $8B00)
    sta KC_HI+KC_RSV
    lda #0
    sta kc_cnt
    rts

; find /EDFC/FONT.BIN and keep its cluster list (SD mounted). kc_font = 1
; if it can be used
kc_init:
    lda #0
    sta kc_font
    jsr find_edfc
    bcs @r
    ldx #10
@m: lda name_font,x
    sta fname,x
    dex
    bpl @m
    MOV32 it_clus, dir_edfc
    jsr find_name
    bcs @r
    MOV32 clus, f_clus
    lda #0
    sta kc_i
    lda #WIN_PAGE
    jsr sram_page
@c: ldx kc_i
    lda clus
    sta KC_C0,x
    lda clus+1
    sta KC_C1,x
    lda clus+2
    sta KC_C2,x
    lda clus+3
    sta KC_C3,x
    inc kc_i
    bmi @end                ; 128 clusters
    jsr next_cluster
    bcc @c
@end:
    lda kc_i
    sta KC_NCLS
    lda #1
    sta kc_font
    lda #SRAM_MENU
    jsr sram_page
@r: rts
name_font: .byte "FONT    BIN"

; waiting bit of slot X: kc_wtst Z clear if set; kc_wset / kc_wclr. Keep X
kc_wtst:
    txa
    and #7
    tay
    txa
    lsr
    lsr
    lsr
    stx kc_wx
    tax
    lda KC_WAIT,x
    and kc_bit,y
    ldx kc_wx
    and #$FF
    rts
kc_wset:
    jsr kc_wpos
    ora kc_bit,y
    sta KC_WAIT,x
    ldx kc_wx
    rts
kc_wclr:
    jsr kc_wpos
    and kc_nbit,y
    sta KC_WAIT,x
    ldx kc_wx
    rts
kc_wpos:                    ; Y = bit, X = byte, A = its value
    stx kc_wx
    txa
    and #7
    tay
    txa
    lsr
    lsr
    lsr
    tax
    lda KC_WAIT,x
    rts
kc_bit:  .byte 1, 2, 4, 8, 16, 32, 64, 128
kc_nbit: .byte $FE, $FD, $FB, $F7, $EF, $DF, $BF, $7F

; slot of glyph kc_g. Carry clear: X = its slot. Carry set: X = empty slot
kc_find:
    lda kc_g+1
    asl
    asl
    asl
    eor kc_g
    and #$7F
    tax
@p: lda KC_HI,x
    cmp #$FF
    beq @empty
    cmp kc_g+1
    bne @nx
    lda KC_LO,x
    cmp kc_g
    beq @hit
@nx:
    inx
    txa
    and #$7F
    tax
    jmp @p
@hit:
    clc
    rts
@empty:
    sec
    rts

; tile of slot X
kc_tile_of:
    txa
    cpx #KC_RSV
    bcs @hi
    adc #1                  ; slots 0-30: tiles $01-$1F
    rts
@hi:
    adc #$A0 - 32 - 1       ; slots 32-127: tiles $A0-$FF (carry set)
    rts

; A = tile for glyph kc_g, put in the cache (loaded by kc_load) if needed;
; '?' without the font or when the cache is full
kc_need:
    lda kc_font
    beq @q
    jsr kc_find
    bcc kc_tile_of
    lda kc_cnt
    cmp #KC_MAX
    bcs @full
    inc kc_cnt
    lda kc_g
    sta KC_LO,x
    lda kc_g+1
    sta KC_HI,x
    jsr kc_wset
    jmp kc_tile_of
@full:
    lda #1
    sta kc_over
@q: lda #'?'
    rts

; A = tile for glyph kc_g if it is loaded, else '?'
kc_look:
    lda kc_font
    beq @q
    jsr kc_find
    bcs @q
    jsr kc_wtst
    bne @q
    jmp kc_tile_of
@q: lda #'?'
    rts

; all 2-byte characters of the name at (kc_p) into the cache
kc_want:
    ldy #0
@l: lda (kc_p),y
    beq @r
    bmi @w
    iny
    bne @l
@r: rts
@w: iny
    jsr kc_dec
    bcs @r
    sty kc_t
    jsr kc_need
    ldy kc_t
    bne @l
    rts

; kc_g = glyph of the 2-byte character with lead A, (kc_p),y its second
; byte; Y past it. A second byte is never 0 (a terminator): glyphs with low
; byte 0 are stored as $DC, block + 1. Carry set: no second byte
kc_dec:
    sta kc_g+1
    lda (kc_p),y
    beq @cut
    iny
    sta kc_g
    lda kc_g+1
    cmp #KC_LEAD0
    beq @z
    bcs @ext
    and #$7F
    sta kc_g+1
    clc
    rts
@ext:
    cmp #KC_HANGUL
    bne @lx
    lda (kc_p),y            ; Hangul a, b: n = (a - 1) << 7 | b & 127
    beq @cut
    iny
    asl
    sta kc_g+1
    lda kc_g
    sec
    sbc #1
    lsr
    ror kc_g+1
    adc #>24320             ; (carry clear: n < 11172)
    ldx kc_g+1
    stx kc_g
    sta kc_g+1
    clc
    rts
@lx:
    sbc #KC_HANGUL + 1      ; $DE-$E0 (carry set)
    cmp #3
    bcs @cut
    tax
    lda kc_xhi,x
    sta kc_g+1
    clc
    rts
@z: ldx kc_g
    dex
    stx kc_g+1
    lda #0
    sta kc_g
    clc
    rts
@cut:
    sec
    rts
kc_xhi: .byte >23808, >24064, >23552   ; Greek, Cyrillic, Latin Ext.

; one character of (kc_p),y to PPUDATA, Y past it
put_ech:
    lda (kc_p),y
    bmi @w
    sta PPUDATA
    iny
    rts
@w: iny
    jsr kc_dec
    bcs @z                  ; cut in half: '?', Y on the 0
    sty kc_t
    jsr kc_look
    sta PPUDATA
    ldy kc_t
    rts
@z: lda #'?'
    sta PPUDATA
    rts

; name at (kc_p), at most kc_n bytes, from row A column X: kc_w characters
; on that row, then up to kc_w on the next (rendering off)
kc_name2:
    sta kc_r
    stx kc_c
    jsr gotoxy
    lda #0
    sta kc_j
    sta kc_i                ; 0 = first row
    ldy #0
@l: cpy kc_n
    bcs @r
    lda (kc_p),y
    beq @r
    lda kc_j
    cmp kc_w
    bcc @put
    lda kc_i
    bne @r
    inc kc_i
    lda #0
    sta kc_j
    sty kc_t
    lda kc_r
    clc
    adc #1
    ldx kc_c
    jsr gotoxy
    ldy kc_t
@put:
    jsr put_ech
    inc kc_j
    jmp @l
@r: rts

; kc_q = KC_ROWS + A * 32
kc_rowptr:
    pha
    lsr
    lsr
    lsr
    clc
    adc #>KC_ROWS
    sta kc_q+1
    pla
    asl
    asl
    asl
    asl
    asl
    sta kc_q
    rts

; KC_ROW += A
kc_put:
    ldx kc_o
    sta KC_ROW,x
    inc kc_o
    rts

; translate the visible list rows (and the START: name) to tiles, load the
; glyphs they need. Page 8 mapped on entry and exit.
kc_page:
    lda #0
    sta kc_try
@again:
    lda #0
    sta kc_over
    lda #TG_L               ; the list screen's texts first (lang.s)
    jsr txt_ptr
    jsr kc_want
    lda err                 ; and the error message
    beq @row0
    lda #T_ERR_PRE
    jsr txt_ptr
    jsr kc_want
    jsr err_tid
    bcs @row0
    jsr txt_ptr
    jsr kc_want
@row0:
    lda #0
    sta kc_v
@row:
    lda #0
    sta kc_o
    lda kc_v
    clc
    adc top
    cmp dcount
    bcs @pad
    jsr rec_of
    lda rec
    sta kc_p
    lda rec+1
    sta kc_p+1
    ldy #0
@c: lda (kc_p),y
    beq @end
    bmi @w
    iny
    jsr kc_put
    jmp @chk
@w: iny
    jsr kc_dec
    bcs @end
    sty kc_t
    jsr kc_need
    jsr kc_put
    ldy kc_t
@chk:
    lda kc_o
    cmp #KC_W - 1
    bcc @c
@end:
    ldy #REC_ATTR
    lda (rec),y
    and #$10
    beq @pad
    lda #'/'
    jsr kc_put
@pad:
    lda kc_o
    cmp #KC_W
    bcs @copy
    lda #' '
    jsr kc_put
    jmp @pad
@copy:
    lda kc_v
    jsr kc_rowptr
    lda #WIN_PAGE
    jsr sram_page
    ldy #KC_W - 1
@cp: lda KC_ROW,y
    sta (kc_q),y
    dey
    bpl @cp
    lda #SRAM_MENU
    jsr sram_page
    inc kc_v
    lda kc_v
    cmp #VIS
    beq :+
    jmp @row
:   jsr lg_valid            ; the START: row's name
    bcs @lg_no
    lda #<(LG + $14)
    sta kc_p
    lda #>(LG + $14)
    sta kc_p+1
    jsr kc_want
@lg_no:
    lda kc_over
    beq kc_load
    lda kc_try              ; full: start again with an empty cache, once
    bne kc_load
    inc kc_try
    jsr kc_reset
    jmp @again

; load the glyphs of all slots marked "not loaded": one FONT.BIN sector
; read serves every waiting glyph in it; tiles go to CHR KC_STGN per vblank
kc_load:
    lda #0
    sta kc_o
@find:
    ldx #0
@s: jsr kc_wtst
    bne @found
@n: inx
    bpl @s
    jmp kc_flush
@found:
    jsr kc_sec_of           ; sector of slot X
    lda kc_t
    sta kc_s
    lda kc_t+1
    sta kc_s+1
    jsr kc_read
    bcc @have
    lda #0                  ; read error: no font from now on
    sta kc_font
    ldx #127                ; drop every waiting glyph
@d: jsr kc_wtst
    beq :+
    lda #$FF
    sta KC_HI,x
    jsr kc_wclr
:   dex
    bpl @d
    jmp kc_flush
@have:
    lda #0
    sta kc_i
@g: ldx kc_i
    jsr kc_wtst
    beq @gn
    jsr kc_sec_of
    lda kc_t
    cmp kc_s
    bne @gn
    lda kc_t+1
    cmp kc_s+1
    bne @gn
    jsr kc_stage            ; slot kc_i: glyph from SECBUF
@gn:
    inc kc_i
    bpl @g
    jmp @find

; kc_t = FONT.BIN sector of slot X (glyph >> 6)
kc_sec_of:
    lda #0
    sta kc_t+1
    lda KC_HI,x
    sta kc_t
    lda KC_LO,x
    asl
    rol kc_t
    rol kc_t+1
    asl
    rol kc_t
    rol kc_t+1
    rts

; SECBUF = FONT.BIN sector kc_s. Carry set on errors
kc_read:
    lda kc_s
    sta kc_t
    lda kc_s+1
    sta kc_t+1
    ldx spc_shift
    beq @ci
@sh:
    lsr kc_t+1
    ror kc_t
    dex
    bne @sh
@ci:
    lda kc_t+1
    bne @bad0
    lda #WIN_PAGE
    jsr sram_page
    ldx kc_t
    cpx KC_NCLS
    bcs @bad
    lda KC_C0,x
    sta clus
    lda KC_C1,x
    sta clus+1
    lda KC_C2,x
    sta clus+2
    lda KC_C3,x
    sta clus+3
    lda #SRAM_MENU
    jsr sram_page
    jsr clus_to_lba
    lda spc
    sec
    sbc #1
    and kc_s
    clc
    adc lba
    sta lba
    bcc @rd
    inc lba+1
    bne @rd
    inc lba+2
    bne @rd
    inc lba+3
@rd:
    jmp sd_read
@bad:
    lda #SRAM_MENU
    jsr sram_page
@bad0:
    sec
    rts

; slot kc_i: its 8 bytes from SECBUF to the staging buffer, loaded mark;
; a full staging buffer goes to CHR
kc_stage:
    ldx kc_i
    jsr kc_wclr
    jsr kc_tile_of
    ldx kc_o
    sta KC_STGT,x
    txa
    asl
    asl
    asl
    sta kc_t+1              ; staging offset
    ldx kc_i
    lda KC_LO,x
    and #31
    asl
    asl
    asl
    sta kc_t                ; offset in the sector half
    lda KC_LO,x
    and #32
    bne @hi
    ldy kc_t
    ldx kc_t+1
    lda #8
    sta kc_j
@l: lda SECBUF,y
    sta KC_STG,x
    iny
    inx
    dec kc_j
    bne @l
    beq @next
@hi:
    ldy kc_t
    ldx kc_t+1
    lda #8
    sta kc_j
@h: lda SECBUF+256,y
    sta KC_STG,x
    iny
    inx
    dec kc_j
    bne @h
@next:
    inc kc_o
    lda kc_o
    cmp #KC_STGN
    bne @r
    jmp kc_flush
@r: rts

; staged glyphs -> CHR (plane 0 = glyph, plane 1 = 0: colour 1), in vblank
kc_flush:
    lda kc_o
    bne @go
    rts
@go:
    jsr vwait
    ldx #0
    ldy #0
@t: lda PPUSTATUS
    lda KC_STGT,x
    lsr
    lsr
    lsr
    lsr
    sta PPUADDR
    lda KC_STGT,x
    asl
    asl
    asl
    asl
    sta PPUADDR
    .repeat 8
    lda KC_STG,y
    sta PPUDATA
    iny
    .endrepeat
    lda #0
    .repeat 8
    sta PPUDATA
    .endrepeat
    inx
    cpx kc_o
    bne @t
    lda #0
    sta kc_o
    jmp fix_scroll

; ---------------------------------------------------------------- names
; LFNBUF (UTF-16, from lfn_part) -> namebuf in the encoding above
lfn_conv:
    ldx #0
    ldy #0
@l: cpx lfn_end
    bcc :+
@x: jmp @end
:
    lda LFNBUF+1,x          ; fast path: ASCII
    bne @slow
    lda LFNBUF,x
    beq @x                  ; 0000
    cmp #32
    bcc @slow
    cmp #127
    bcs @slow
    inx
    inx
    cpy #NAME_MAX
    bcs @x
    sta namebuf,y
    iny
    jmp @l
@slow:
    lda LFNBUF,x
    sta tmp
    lda LFNBUF+1,x
    sta tmp+1
    inx
    inx
    ora tmp
    beq @x                  ; 0000
    lda tmp
    and tmp+1
    cmp #$FF
    beq @x                  ; FFFF
    lda tmp+1
    bne @wide
    lda tmp
    cmp #32
    bcc @q
    cmp #127
    bcc @one
    cmp #$A0                ; U+00A0-00FF: glyphs 23296+
    bcc @q
    lda #$DB
    jmp @two
@q: lda #'?'
@one:
    cpy #NAME_MAX
    bcc @fb1
    jmp @end
@fb1:
    sta namebuf,y
    iny
    bne @l
@wide:
    cmp #1                  ; U+01xx, 03xx, 04xx: lead, low byte
    bne :+
    lda #$E0
    bne @ext
:   cmp #3
    bne :+
    lda #$DE
    bne @ext
:   cmp #4
    bne :+
    lda #$DF
    bne @ext
:   cmp #$AC                ; Hangul U+AC00-D7A3: 3 bytes
    bcc @nh
    cmp #$D8
    bcs @nh
    cmp #$D7
    bne :+
    lda tmp
    cmp #$A4
    bcs @q3
:   lda tmp+1
    sec
    sbc #$AC
    sta tmp+2
    lda tmp
    asl
    rol tmp+2
    inc tmp+2               ; a = (n >> 7) + 1
    lda tmp
    ora #$80                ; b
    sta tmp
    tya
    clc
    adc #3
    cmp #NAME_MAX + 1
    bcs @end3
    lda #KC_HANGUL
    sta namebuf,y
    iny
    lda tmp+2
    sta namebuf,y
    iny
    lda tmp
    sta namebuf,y
    iny
    jmp @l
@end3:
    jmp @end
@ext:
    sta tmp+2
    lda tmp
    beq @fb2
    jmp @st
@fb2:
@q3:
    jmp @q
@nh:
    cmp #$FF                ; halfwidth katakana U+FF61-FF9F: as fullwidth
    bne @w30                ; (so the dakuten marks compose too)
    lda tmp
    cmp #$61
    bcc @wff
    cmp #$A0
    bcs @wff
    stx kc_t
    tax
    lda hwk_tab-$61,x
    sta tmp
    ldx kc_t
    lda #$30
    bne @w30
@wff:
    lda #$FF
@w30:
    cmp #$30
    bne @nk
    lda tmp                 ; combining (han)dakuten U+3099/309A after a
    cmp #$99                ; kana (NFD names): the composed character,
    bcc @k30                ; kana + 1 / + 2 (U+3046/30A6 + 3099: U+3094/30F4)
    cmp #$9B
    bcs @k30
    cpy #2
    bcc @k30
    lda namebuf-2,y
    cmp #$80
    bne @k30
    lda namebuf-1,y
    cmp #$46
    beq @vu
    cmp #$A6
    beq @vu
    lda tmp
    sec
    sbc #$98
    clc
    adc namebuf-1,y
    sta namebuf-1,y
    jmp @l
@vu:
    clc
    adc #$4E
    sta namebuf-1,y
    jmp @l
@k30:
    lda #$80
    bne @two
@nk:
    cmp #$FF
    bne :+
    lda #$81
    bne @two
:   cmp #$20                ; U+2000-26FF: glyphs 21504+
    bcs @fb3
    jmp @q
@fb3:
    cmp #$27
    bcs :+
    adc #$D4 - $20          ; (carry clear)
    bne @two
:   cmp #$4E
    bcs @fb4
    jmp @q
@fb4:
    cmp #$A0
    bcc @fb5
    jmp @q
@fb5:
    sec
    sbc #$4E
    clc
    adc #$82
@two:
    sta tmp+2
    lda tmp
    bne @st
    lda tmp+2               ; low byte 0: $DC, block + 1
    and #$7F
    clc
    adc #1
    sta tmp
    lda #KC_LEAD0
    sta tmp+2
@st:
    tya
    clc
    adc #2
    cmp #NAME_MAX + 1
    bcs @end
    lda tmp+2
    sta namebuf,y
    iny
    lda tmp
    sta namebuf,y
    iny
    jmp @l
@end:
    lda #0
    sta namebuf,y
    rts

; (nm) in the encoding above -> LFNBUF (UTF-16), lfn_len characters.
; Carry set: more than 63 characters
lfn_unconv:
    ldy #0
    ldx #0
@l: lda (nm),y
    bne @fb6
    jmp @end
@fb6:
    bmi @w
    sta LFNBUF,x
    lda #0
    sta LFNBUF+1,x
    iny
    jmp @adv
@w: cmp #KC_HANGUL
    bcc @w0
    bne @wx
    iny                     ; Hangul a, b -> U+AC00 + n
    lda (nm),y
    bne @fb7
    jmp @end
@fb7:
    sec
    sbc #1
    sta tmp
    iny
    lda (nm),y
    bne @fb8
    jmp @end
@fb8:
    asl
    lsr tmp
    ror
    sta LFNBUF,x
    lda tmp
    adc #$AC                ; (carry clear)
    sta LFNBUF+1,x
    iny
    jmp @adv
@wx:
    sbc #$DE                ; $DE, $DF, $E0 -> U+03, 04, 01xx (carry set)
    cmp #2
    bne :+
    lda #$FE
:   clc
    adc #3
    sta LFNBUF+1,x
    iny
    lda (nm),y
    beq @end
    sta LFNBUF,x
    iny
    jmp @adv
@w0:
    cmp #KC_LEAD0
    bne @w1
    iny
    lda (nm),y
    beq @end
    sec
    sbc #1                  ; block
    jsr @blk
    sta LFNBUF+1,x
    lda #0
    sta LFNBUF,x
    iny
    jmp @adv
@w1:
    and #$7F
    jsr @blk
    sta LFNBUF+1,x
    iny
    lda (nm),y
    beq @end                ; cut in half: dropped
    sta LFNBUF,x
    iny
    jmp @adv
@blk:                       ; block -> UTF-16 high byte
    cmp #0
    beq @h30
    cmp #1
    beq @hff
    cmp #91
    beq @h00
    cmp #84
    bcc @cjk
    adc #<($20 - 84 - 1)    ; (carry set)
    bne @hi
@h00:
    lda #0
    beq @hi
@cjk:
    adc #$4E - 2            ; (carry clear)
    bne @hi
@h30:
    lda #$30
    bne @hi
@hff:
    lda #$FF
@hi:
    rts
@adv:
    inx
    inx
    cpx #128
    beq @fb9
    jmp @l
@fb9:
    sec
    rts
@end:
    txa
    lsr
    sta lfn_len
    clc
    rts

; U+FF61-FF9F -> U+30xx (low byte), NFKC; FF9E/FF9F -> combining 3099/309A
hwk_tab:
    .byte $02,$0C,$0D,$01,$FB,$F2,$A1,$A3,$A5,$A7,$A9,$E3,$E5,$E7,$C3,$FC
    .byte $A2,$A4,$A6,$A8,$AA,$AB,$AD,$AF,$B1,$B3,$B5,$B7,$B9,$BB,$BD,$BF
    .byte $C1,$C4,$C6,$C8,$CA,$CB,$CC,$CD,$CE,$CF,$D2,$D5,$D8,$DB,$DE,$DF
    .byte 224, 225, 226, 228, 230, 232, 233, 234, 235, 236, 237, 239, 243, 153, 154   ; (decimal)
