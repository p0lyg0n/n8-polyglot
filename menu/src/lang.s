; Menu texts in 10 languages. Every text has an id (T_..., texts.inc, built
; by tools/mk_fontbin.py from lang/*.txt). English is in the ROM; the other
; languages are blocks in /EDFC/FONT.BIN: the chosen one is loaded into
; save SRAM page LANG_PAGE ($6000: 2-byte address per id, then the texts in
; the name encoding of kanji.s). Without FONT.BIN the menu is English.
;
; Drawing: txt (A = id) at the current PPU address, glyphs must be in the
; cache already. Screens load the glyphs of their texts first: tx_group
; (A = TG_x, rendering off); the list's own texts (TG_L) are kept in the
; cache by kc_page. "%" in a text prints tx_num in decimal.
;
; The choice is kept in save SRAM page 8 as lang, lang ^ $A5 (no setting:
; English). Start on the help screen goes to the next language.

LANG_PAGE = 11              ; save SRAM page (BIOS boot data only)
LANG_SAVE = $7FFE           ; page 8
TXBUF     = SECBUF          ; a text of the loaded language, copied here
tx_w      = $06E7           ; txt_w: width to fill

.macro TXT id
    lda #id
    jsr txt
.endmacro
.macro TXTW id, w           ; text, then spaces up to w tiles
    lda #w
    sta tx_w
    lda #id
    jsr txt_w
.endmacro
.macro TXTAT id, row, col
    lda #row
    ldx #col
    jsr gotoxy
    lda #id
    jsr txt
.endmacro

lang_load:                  ; (page 8 selected)
    lda LANG_SAVE
    cmp #10
    bcs @def
    eor #$A5
    cmp LANG_SAVE+1
    bne @def
    lda LANG_SAVE
    sta lang
    rts
@def:
    lda #0
    sta lang
    rts
lang_store:
    lda lang
    sta LANG_SAVE
    eor #$A5
    sta LANG_SAVE+1
    rts

; load the block of `lang` from FONT.BIN into LANG_PAGE (kc_init done).
; lang_n = languages available (1 = English only). A language that cannot
; be loaded falls back to English (the saved choice stays).
lang_set:
    lda #1
    sta lang_n
    lda kc_font
    bne :+
@en0:
    jmp @en
:   lda #<LANG_SEC          ; directory
    sta kc_s
    lda #>LANG_SEC
    sta kc_s+1
    jsr kc_read
    bcs @en0
    ldx #3
@m: lda SECBUF,x
    cmp lang_magic,x
    bne @en
    dex
    bpl @m
    lda SECBUF+4
    cmp #LANG_VERSION
    bne @en
    ldx SECBUF+5
    inx
    stx lang_n
    lda lang
    beq @r
    cmp lang_n
    bcs @en
    asl                     ; entry (lang - 1) * 4 + 8
    asl
    tax
    lda SECBUF+4,x
    sta kc_s
    lda SECBUF+5,x
    sta kc_s+1
    lda SECBUF+6,x
    sta tx_cnt              ; sectors
    lda #$60
    sta tx_num+1            ; destination page in the $6000 window
@sec:
    jsr kc_read
    bcs @en
    lda #LANG_PAGE
    jsr sram_page
    lda #0
    sta ptr
    lda tx_num+1
    sta ptr+1
    ldy #0
@c: lda SECBUF,y
    sta (ptr),y
    iny
    bne @c
    inc ptr+1
@c2:
    lda SECBUF+256,y
    sta (ptr),y
    iny
    bne @c2
    lda #SRAM_MENU
    jsr sram_page
    inc tx_num+1
    inc tx_num+1
    inc kc_s
    bne :+
    inc kc_s+1
:   dec tx_cnt
    bne @sec
    lda #0                  ; SECBUF no longer holds a FAT sector
    sta fc_ok
@r: lda lang
    sta lang_cur
    rts
@en:
    lda #0
    sta fc_ok
    lda #SRAM_MENU
    jsr sram_page
    lda #0
    sta lang_cur
    rts
lang_magic: .byte "N8PG"

; kc_p = text A of the current language (ROM, or a copy in TXBUF)
txt_ptr:
    ldx lang_cur
    bne @l
    tax
    lda tx_en_lo,x
    sta kc_p
    lda tx_en_hi,x
    sta kc_p+1
    rts
@l: asl
    tax
    lda #LANG_PAGE
    jsr sram_page_x
    lda $6000,x
    sta ptr
    lda $6001,x
    sta ptr+1
    ldy #0
@c: lda (ptr),y
    sta TXBUF,y
    beq @e
    iny
    bne @c
    dey
    lda #0
    sta TXBUF,y
@e: lda #SRAM_MENU
    jsr sram_page_x
    lda #0
    sta fc_ok
    lda #<TXBUF
    sta kc_p
    lda #>TXBUF
    sta kc_p+1
    rts

; sram_page keeping X (A = page)
sram_page_x:
    stx kc_wx
    jsr sram_page
    ldx kc_wx
    rts

; glyphs of text group A (TG_x) into the cache
tx_group:
    jsr txt_ptr
    jsr kc_want
    jmp kc_load

; text A -> KC_ROW tiles, tx_cnt of them (glyphs must be loaded)
tx_prep:
    ldx #0
    stx tx_cnt
tx_app:                     ; (appended to KC_ROW)
    jsr txt_ptr
tx_kcp:                     ; (the encoded text at kc_p)
    ldy #0
@l: lda (kc_p),y
    beq @r
    cmp #'%'
    beq @num
    cmp #$80
    bcs @w
    iny
@put:
    ldx tx_cnt
    cpx #32
    bcs @l
    sta KC_ROW,x
    inc tx_cnt
    jmp @l
@w: iny
    jsr kc_dec
    bcs @q
    sty kc_t
    jsr kc_look
    ldy kc_t
    jmp @put
@q: lda #'?'
    ldx tx_cnt
    sta KC_ROW,x
    inc tx_cnt
@r: rts
@num:
    iny
    bit tx_num+1            ; $FFxx: "%" kept (dirsort.s)
    bpl :+
    jmp @put
:   sty kc_t
    jsr tx_dec
    ldy kc_t
    jmp @l

; A appended to KC_ROW
tx_ch:
    ldx tx_cnt
    cpx #32
    bcs :+
    sta KC_ROW,x
    inc tx_cnt
:   rts

; A in hex appended to KC_ROW
tx_hex:
    pha
    lsr
    lsr
    lsr
    lsr
    jsr @n
    pla
    and #15
@n: cmp #10
    bcc :+
    adc #6                  ; (carry set: + 7)
:   adc #'0'
    jmp tx_ch

; KC_ROW right-aligned in A tiles at the current PPU address
tx_right:
    sec
    sbc tx_cnt
    bcc @o
    beq @o
    tax
    lda #' '
@s: sta PPUDATA
    dex
    bne @s
@o: jmp tx_out

; KC_ROW padded with spaces to tx_w tiles
tx_pad:
    lda #' '
@l: ldx tx_cnt
    cpx tx_w
    bcs @r
    sta KC_ROW,x
    inc tx_cnt
    bne @l
@r: rts

; KC_ROW (tx_cnt tiles) to PPUDATA
tx_out:
    ldx #0
@l: cpx tx_cnt
    beq @r
    lda KC_ROW,x
    sta PPUDATA
    inx
    bne @l
@r: rts

; text A at the current PPU address (rendering off); tx_cnt = tiles
txt:
    jsr tx_prep
    jmp tx_out

; text A, then spaces up to tx_w tiles
txt_w:
    jsr tx_prep
    jsr tx_pad
    jmp tx_out

; text A at row tx_r, column 1, 30 tiles, while the screen is shown: glyphs
; loaded, then drawn in a vblank
tx_live:
    sta tx_id
    jsr tx_group            ; (any text: loads its glyphs)
    lda #30
    sta tx_w
    lda tx_id
    jsr tx_prep
    jsr tx_pad
    jsr vwait
    lda tx_r
    ldx #1
    jsr gotoxy
    jsr tx_out
    jmp fix_scroll
tx_status:
    ldx #STATUS_ROW
    stx tx_r
    jmp tx_live

; tx_num in decimal into KC_ROW, no leading zeros
tx_dec:
    lda tx_num
    sta tmp
    lda tx_num+1
    sta tmp+1
    ldx #0                  ; digits pushed
@d: lda #0                  ; tmp /= 10, remainder in A
    ldy #16
@b: asl tmp
    rol tmp+1
    rol
    cmp #10
    bcc :+
    sbc #10
    inc tmp
:   dey
    bne @b
    pha
    inx
    lda tmp
    ora tmp+1
    bne @d
@o: pla
    ora #'0'
    ldy tx_cnt
    sta KC_ROW,y
    inc tx_cnt
    dex
    bne @o
    rts

; tiles of text A (for centring): A = count
tx_len:
    jsr txt_ptr
    ldx #0
    ldy #0
@l: lda (kc_p),y
    beq @r
    inx
    iny
    cmp #$80
    bcc @l
    cmp #KC_HANGUL          ; 3 bytes
    bne :+
    iny
:   iny
    bne @l
@r: txa
    rts

; text A centred on row tx_r (rendering off)
txt_c:
    sta tx_id
    jsr tx_len
    eor #$FF
    sec
    adc #32
    lsr
    tax
    lda tx_r
    jsr gotoxy
    lda tx_id
    jmp txt

.include "texts.inc"
