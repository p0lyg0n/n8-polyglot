; Recent games and favorites: /EDFC/FAV.BIN (created if missing), 3 sectors
; in its first cluster:
;   sector 0:    recent games, newest first, 8 x 64 bytes
;   sectors 1-2: favorites, 2 x 8 x 64 bytes (empty slots allowed)
; An entry is the last-game record (lastgame.s): "N8LG", volume ID, folder
; cluster, file cluster, size, name (23 characters); unused = no magic.
; Start opens the list (fav_screen): A starts the entry (through lg_start),
; Select removes it, B / Start go back. The file menu adds / removes a
; favorite (FAVORITE +-).

FENT     = $0680            ; entry being built (KC_ROW area, free here)
FENT_LEN = $14 + LG_NAME + 1
FAV_OK   = $7A05            ; SRAM page 9: 1 = FAV.BIN usable
FAV_LBA  = $7A01            ; SRAM page 9: its first sector
FL       = $0600            ; screen: entries (sector * 8 + slot), 24
fl_n     = $0618            ; (LFNBUF: free here; KC_STG is not: kc_load)
fl_sel   = $0619
fl_nrec  = $061A
fl_k     = $061B
FL_ROW_R = 4                ; recent rows 4-9 (6 shown; row 2 empty)
FL_ROW_F = 12               ; favorite rows 12-27
FL_COL   = 3                ; names; the cursor one column left

; FENT = record of the selected file in cur_dir
ent_build:
    ldy #3
@f: lda lg_magic,y
    sta FENT,y
    lda vol_id,y
    sta FENT+4,y
    lda cur_dir,y
    sta FENT+8,y
    dey
    bpl @f
    jsr sel_rec
    ldx #7                  ; cluster and size (adjacent in the LIST record)
    ldy #REC_CLUS+7
@c: lda (rec),y
    sta FENT+$0C,x
    dey
    dex
    bpl @c
    ldy #0
@n: lda (rec),y
    sta FENT+$14,y
    beq @r
    iny
    cpy #LG_NAME
    bne @n
    lda #0
    sta FENT+$14,y
@r: rts

; find /EDFC/FAV.BIN, create it if missing (SD mounted, EDFC found)
fav_init:
    lda #WIN_PAGE
    jsr sram_page
    lda #0
    sta FAV_OK
    lda #SRAM_MENU
    jsr sram_page
    lda spc                 ; the 3 sectors must be in one cluster
    cmp #4
    bcs :+
@r0:
    rts
:   jsr find_edfc
    bcs @r0
    ldx #10
@m: lda name_fav,x
    sta fname,x
    dex
    bpl @m
    MOV32 it_clus, dir_edfc
    jsr find_name
    bcc @have
    tax
    bne @r                  ; read error
    MOV32 dw_dir, dir_edfc
    lda #0
    sta nm+1                ; no long name
    sta w_attr
    lda #<1536
    sta w_size
    lda #>1536
    sta w_size+1
    lda #0
    sta w_size+2
    sta w_size+3
    jsr file_create
    bcs @r
    MOV32 f_clus, w_clus
@have:
    MOV32 clus, f_clus
    jsr clus_to_lba
    lda #WIN_PAGE
    jsr sram_page
    ldx #3
@l: lda lba,x
    sta FAV_LBA,x
    dex
    bpl @l
    lda #1
    sta FAV_OK
    lda #SRAM_MENU
    jsr sram_page
@r: rts
name_fav: .byte "FAV     BIN"

; lba = FAV.BIN sector A. Carry set: no FAV.BIN
fav_lba:
    pha
    lda #WIN_PAGE
    jsr sram_page
    pla
    ldx FAV_OK
    beq @no
    clc
    adc FAV_LBA
    sta lba
    lda FAV_LBA+1
    adc #0
    sta lba+1
    lda FAV_LBA+2
    adc #0
    sta lba+2
    lda FAV_LBA+3
    adc #0
    sta lba+3
    lda #SRAM_MENU
    jsr sram_page
    clc
    rts
@no:
    lda #SRAM_MENU
    jsr sram_page
    sec
    rts

; SECBUF = FAV.BIN sector A / SECBUF -> sector A. Carry set on errors
fav_read:
    jsr fav_lba
    bcs @r
    jmp sd_read
@r: rts
fav_write:
    jsr fav_lba
    bcs @r
    jmp sd_write
@r: rts

; ptr = SECBUF + 64 * A (A = slot 0-7)
slot_ptr:
    pha
    asl
    asl
    asl
    asl
    asl
    asl
    sta ptr
    pla
    lsr
    lsr
    clc
    adc #>SECBUF
    sta ptr+1
    rts

; carry clear: slot (ptr) holds FENT's file (same folder, cluster, size)
slot_is_fent:
    ldy #3
@m: lda (ptr),y
    cmp lg_magic,y
    bne @no
    dey
    bpl @m
    ldy #$13
@c: lda (ptr),y
    cmp FENT,y
    bne @no
    dey
    cpy #4
    bcs @c
    clc
    rts
@no:
    sec
    rts

; slot (ptr) is valid for this card (magic, volume ID): carry clear
slot_valid:
    ldy #3
@m: lda (ptr),y
    cmp lg_magic,y
    bne @no
    dey
    bpl @m
    ldy #7
@v: lda (ptr),y
    cmp vol_id-4,y
    bne @no
    dey
    cpy #4
    bcs @v
    clc
    rts
@no:
    sec
    rts

; LG (just stored) to the front of the recent list
recent_push:                ; (FENT: built by lg_store)
    lda #0
    jsr fav_read
    bcs @r
    ldx #0                  ; the same file already there: X = its slot
@f: txa
    pha
    jsr slot_ptr
    jsr slot_is_fent
    pla
    tax
    bcc @dup
    inx
    cpx #8
    bne @f
    ldx #7                  ; else the oldest goes
@dup:
    txa                     ; slots X-1 .. 0 one down
    beq @put
    sta fl_k
@sh:
    lda fl_k
    jsr slot_ptr
    lda ptr                 ; (ptr) = slot k, (src) = slot k-1
    sec
    sbc #64
    sta src
    lda ptr+1
    sbc #0
    sta src+1
    ldy #63
@cp:
    lda (src),y
    sta (ptr),y
    dey
    bpl @cp
    dec fl_k
    bne @sh
@put:
    ldy #63
@z: lda #0
    cpy #FENT_LEN
    bcs :+
    lda FENT,y
:   sta SECBUF,y
    dey
    bpl @z
    lda #0
    jmp fav_write
@r: rts

; file menu: the selected file into the favorites, or out if it is there.
; A = 0 added, 1 removed, 2 full or no FAV.BIN
fav_toggle:
    jsr ent_build
    lda #1
    sta fl_k                ; sector
@s: lda fl_k
    jsr fav_read
    bcs @fail
    ldx #0
@f: txa
    pha
    jsr slot_ptr
    jsr slot_is_fent
    pla
    tax
    bcc @rm
    inx
    cpx #8
    bne @f
    inc fl_k
    lda fl_k
    cmp #3
    bne @s
    lda #1                  ; not there: first free slot
    sta fl_k
@s2:
    lda fl_k
    jsr fav_read
    bcs @fail
    ldx #0
@e: txa
    pha
    jsr slot_ptr
    ldy #0
    lda (ptr),y
    cmp lg_magic
    beq @used
    ldy #FENT_LEN-1
@c: lda FENT,y
    sta (ptr),y
    dey
    bpl @c
    pla
    lda fl_k
    jsr fav_write
    bcs @fail
    lda #0
    rts
@used:
    pla
    tax
    inx
    cpx #8
    bne @e
    inc fl_k
    lda fl_k
    cmp #3
    bne @s2
@fail:
    lda #2
    rts
@rm:
    lda #0
    tay
    sta (ptr),y             ; magic gone
    lda fl_k
    jsr fav_write
    bcs @fail
    lda #1
    rts

; ---------------------------------------------------------------- screen
fav_screen:
    jsr kc_reset            ; the list's glyphs are drawn again later
    lda #0
    sta fl_sel
@again:
    jsr fav_collect         ; FL, fl_n, glyphs loaded
    lda #TG_F               ; and the texts' glyphs
    jsr tx_group
    jsr vwait
    lda #0
    sta PPUMASK
    jsr clear_screen
    lda #$C0                ; headings (rows 3 and 11) in light blue:
    ldx #$FF                ; attribute rows 0 (rows 0-3) and 2 (bottom
    jsr fl_attr             ; half: rows 10-11)
    lda #$D0
    ldx #$F0
    jsr fl_attr
    lda #1
    ldx #2
    jsr gotoxy
    lda #T_F_TITLE
    jsr txt
    lda #FL_ROW_R - 1       ; section headings: symbol, text, grey line
    ldx #1
    jsr gotoxy
    lda #SYM_PLAY
    ldy #T_F_RECENT
    jsr fl_head
    lda #FL_ROW_F - 1
    ldx #1
    jsr gotoxy
    lda #SYM_STAR
    ldy #T_F_FAVS
    jsr fl_head
    lda #STATUS_ROW
    ldx #1
    jsr gotoxy
    lda #T_F_KEYS
    jsr txt
    lda #0
    sta fl_k
@item:
    lda fl_k
    cmp fl_n
    bcs @drawn
    jsr fl_draw
    inc fl_k
    bne @item
@drawn:
    lda fl_n
    bne @some
    lda #FL_ROW_R
    ldx #3
    jsr gotoxy
    lda #T_F_NONE
    jsr txt
    jmp @show
@some:
    lda fl_sel              ; cursor in range
    cmp fl_n
    bcc :+
    ldx fl_n
    dex
    stx fl_sel
:   jsr fl_cursor
@show:
    jsr show
@loop:
    jsr poll_joy
    lda joy_new
    and #BTN_B | BTN_START
    beq :+
    jsr menu_gfx
    jmp redraw
:   lda fl_n
    beq @loop
    lda joy_new
    and #BTN_UP
    beq @dn
    lda fl_sel
    beq @loop
    jsr vwait
    lda #' '
    jsr fl_mark
    dec fl_sel
    jmp @mv
@dn:
    lda joy_new
    and #BTN_DOWN
    beq @a
    ldx fl_sel
    inx
    cpx fl_n
    bcs @loop
    jsr vwait
    lda #' '
    jsr fl_mark
    inc fl_sel
@mv:
    lda #'>'
    jsr fl_mark
    jsr fix_scroll
    jmp @loop
@a: lda joy_new
    and #BTN_A
    beq @sel
    jsr fl_entry            ; (ptr) = the entry in SECBUF
    bcs @loop
    lda #SRAM_MENU          ; -> LG, then the last-game start
    jsr sram_page
    lda #0
    sta LG
    ldy #FENT_LEN-1
@l: lda (ptr),y
    sta LG,y
    dey
    bne @l
    lda lg_magic
    sta LG
    jsr menu_gfx
    jsr redraw
    jmp lg_start
@sel:
    lda joy_new
    and #BTN_SELECT
    bne :+
    jmp @loop
:   jsr fl_remove
    jmp @again

; (ptr) = entry fl_sel, its sector in SECBUF. Carry set on errors
fl_entry:
    ldx fl_sel
    lda FL,x
    pha
    lsr
    lsr
    lsr
    jsr fav_read
    pla
    bcs @r
    and #7
    jsr slot_ptr
    clc
@r: rts

; remove entry fl_sel: a recent game (the rest move up) or a favorite
fl_remove:
    jsr fl_entry
    bcs @r
    ldx fl_sel
    lda FL,x
    cmp #8
    bcs @fav
    and #7                  ; recent: slots k+1..7 one up, slot 7 empty
    sta fl_k
@up:
    lda fl_k
    cmp #7
    beq @last
    jsr slot_ptr
    lda ptr
    clc
    adc #64
    sta src
    lda ptr+1
    adc #0
    sta src+1
    ldy #63
@cp:
    lda (src),y
    sta (ptr),y
    dey
    bpl @cp
    inc fl_k
    bne @up
@last:
    lda #7
    jsr slot_ptr
@fav:
    lda #0
    tay
    sta (ptr),y
    ldx fl_sel
    lda FL,x
    lsr
    lsr
    lsr
    jmp fav_write
@r: rts

; FL = the valid entries (recent, then favorites), their glyphs loaded
fav_collect:
    lda #0
    sta fl_n
    sta fl_nrec
    sta fl_k                ; sector * 8 + slot
@s: lda fl_k
    lsr
    lsr
    lsr
    jsr fav_read
    bcs @done
@e: lda fl_k
    and #7
    jsr slot_ptr
    jsr slot_valid
    bcs @nx
    lda fl_k
    cmp #8
    bcs @add
    lda fl_nrec             ; recent: 7 shown
    cmp #FL_ROW_F - 2 - FL_ROW_R
    bcs @nx
    inc fl_nrec
@add:
    ldx fl_n
    lda fl_k
    sta FL,x
    inc fl_n
   lda ptr                 ; its kanji (loaded below)
    clc
    adc #$14
    sta kc_p
    lda ptr+1
    adc #0
    sta kc_p+1
    jsr kc_want
@nx:
    inc fl_k
    lda fl_k
    cmp #24
    beq @done
    and #7
    bne @e
    beq @s
@done:
    jmp kc_load

; draw entry fl_k (rendering off): its name on its row
fl_draw:
    jsr fl_row_k
    ldx #FL_COL
    jsr gotoxy
    ldx fl_k
    lda FL,x
    pha
    lsr
    lsr
    lsr
    jsr fav_read
    pla
    bcs @r
    and #7
    jsr slot_ptr
    lda ptr
    clc
    adc #$14
    sta kc_p
    lda ptr+1
    adc #0
    sta kc_p+1
    lda #0
    sta kc_j
    ldy #0
@l: cpy #LG_NAME
    bcs @r
    lda kc_j                ; up to column 29: no wrap to the next row
    cmp #30 - FL_COL
    bcs @r
    lda (kc_p),y
    beq @r
    jsr put_ech
    inc kc_j
    jmp @l
@r: rts

; 8 attribute bytes $23xx (A = low byte) = X
fl_attr:
    ldy PPUSTATUS
    ldy #$23
    sty PPUADDR
    sta PPUADDR
    ldy #8
@l: stx PPUDATA
    dey
    bne @l
    rts

; heading at the PPU address: symbol tile A, text Y, a grey line to column 30
fl_head:
    sta PPUDATA
    lda #' '
    sta PPUDATA
    tya
    jsr txt
    lda #' '
    sta PPUDATA
    lda #27
    sec
    sbc tx_cnt
    bcc @r
    beq @r
    tax
    lda #$81                ; (frame line, colour 2)
@l: sta PPUDATA
    dex
    bne @l
@r: rts

; A = row of entry fl_k
fl_row_k:
    lda fl_k
fl_row_a:
    cmp fl_nrec
    bcs @f
    adc #FL_ROW_R
    rts
@f: sbc fl_nrec             ; (carry set)
    clc
    adc #FL_ROW_F
    rts

; '>' at entry fl_sel (rendering off or in vblank)
fl_cursor:
    lda #'>'
fl_mark:
    pha
    lda fl_sel
    jsr fl_row_a
    ldx #FL_COL - 1
    jsr gotoxy
    pla
    sta PPUDATA
    rts
