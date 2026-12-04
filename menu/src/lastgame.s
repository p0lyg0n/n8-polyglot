; Last game / quick start: SELECT ONLY / SELECT + LOAD in the file menu store
; the file, Start loads it from any folder.
;
; Record: save SRAM page 8 (the menu's page, battery backed) at $7FC0, the
; last directory-list slot (MAX_ENTRIES is 127, so the list never reaches
; it). Page 8 survives power-on: the BIOS writes only pages 9-15 (OS.BIN,
; loader at $F080 in the BIOS dump); its one page-8 select ($C13E) is
; followed by PPU writes only.
;   +$00  "N8LG" (written last)
;   +$04  volume ID          +$08  folder cluster (0 = root)
;   +$0C  file cluster       +$10  file size
;   +$14  first LG_NAME bytes of the long name, 0-terminated
; Start checks: the same card (volume ID), then the folder is loaded and the
; entry with that cluster and size is looked up; if it is not there,
; error $4C. Error code: $4C last game not found.

LG       = $7FC0
LG_NAME  = 38              ; bytes kept ($7FD4-$7FFA; $7FFC: dirsort.s)
LG_SHOW  = 23              ; characters on the START: row
LG_ROW   = 27

lg_magic: .byte "N8LG"

; carry clear: a record for this card exists (page 8 mapped on return)
lg_valid:
    lda #SRAM_MENU
    jsr sram_page
    ldy #3
@m: lda LG,y
    cmp lg_magic,y
    bne @no
    dey
    bpl @m
    ldy #3
@v: lda LG+4,y
    cmp vol_id,y
    bne @no
    dey
    bpl @v
    clc
    rts
@no:
    sec
    rts

; record for the selected file in cur_dir (and the recent list, favs.s)
lg_store:
    jsr ent_build           ; FENT (favs.s)
    lda #SRAM_MENU
    jsr sram_page
    lda #0
    sta LG                  ; invalid until the magic is complete again
    ldy #FENT_LEN-1
@c: lda FENT,y
    sta LG,y
    dey
    cpy #4
    bcs @c
    ldy #3
@w: lda lg_magic,y
    sta LG,y
    dey
    bpl @w
    jmp recent_push

; row LG_ROW: "START: <name>" if a record exists, else blank. lg_prep builds
; the 30 tiles in KC_ROW (glyph lookups are slow: never inside a vblank),
; lg_out writes them (rendering off or in vblank)
lg_draw:
    jsr lg_prep
lg_out:
    lda #LG_ROW
    ldx #1
    jsr gotoxy
    jmp tx_out
lg_prep:
    lda #0
    sta tx_cnt
    jsr lg_valid
    bcs @pad
    ldx #0
@s: lda lg_start_txt,x
    jsr tx_ch
    inx
    cpx #7
    bne @s
    lda #<(LG + $14)
    sta kc_p
    lda #>(LG + $14)
    sta kc_p+1
    ldy #0
@l: lda tx_cnt
    cmp #7 + LG_SHOW
    bcs @pad
    cpy #LG_NAME
    bcs @pad
    lda (kc_p),y
    beq @pad
    bmi @w
    iny
    jsr tx_ch
    jmp @l
@w: iny
    jsr kc_dec
    bcs @q                  ; cut in half
    sty kc_t
    jsr kc_look
    jsr tx_ch
    ldy kc_t
    jmp @l
@q: lda #'?'
    jsr tx_ch
@pad:
    lda #30
    sta tx_w
    jmp tx_pad
lg_start_txt: .byte "START: "

; Start: open the stored game's folder (the current one goes on the folder
; stack, so B leads back), put the cursor on the game and start it
lg_start:
    jsr lg_valid
    bcc @have
    rts
@have:
    ldy #3
@same:
    lda LG+8,y
    cmp cur_dir,y
    bne @push
    dey
    bpl @same
    bmi @open
@push:
    lda depth
    cmp #16
    bcs @nopush
    asl
    asl
    tax
    lda cur_dir
    sta dirstack,x
    lda cur_dir+1
    sta dirstack+1,x
    lda cur_dir+2
    sta dirstack+2,x
    lda cur_dir+3
    sta dirstack+3,x
    inc depth
@nopush:
    ldy #3
@cd:
    lda LG+8,y
    sta cur_dir,y
    dey
    bpl @cd
@open:
    jsr open_dir
@window:
    lda err
    bne @show               ; folder unreadable: its error
    lda #0
    sta tmp+1               ; list position
@find:
    lda tmp+1
    cmp dcount
    bcs @missing
    jsr rec_of
    jsr lg_valid            ; page 8 (rec_of keeps it)
    ldx #7
    ldy #REC_CLUS+7
@cmp:
    lda (rec),y
    cmp LG+$0C,x
    bne @nxt
    dey
    dex
    bpl @cmp
    lda tmp+1               ; found
    sta sel
    jsr fix_top
    jsr redraw
    jsr lg_store            ; started from the favorites too: into recent
    jmp start_file
@nxt:
    inc tmp+1
    bne @find
@missing:
    lda win_base            ; big folder: look in the next window
    clc
    adc dcount
    tax
    lda win_base+1
    adc #0
    cmp d_total+1
    bcc @more
    bne @none
    cpx d_total
    bcs @none
@more:
    ldy win_no
    cpy w_no
    bcs @none
    stx win_base
    sta win_base+1
    inc win_no
    jsr load_window
    jmp @window
@none:
    lda #$4C
    sta err
@show:
    jmp redraw
