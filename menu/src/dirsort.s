; Whole folders in PRG RAM, sorted; the list shows a window of them.
;
; dir_load (fat32.s) puts every entry of the folder (up to MAXN) into the
; game's PRG RAM, free while the menu runs (the loader overwrites it), one
; 128-byte slot per entry, 16 per 2 KB page (pages 0-127):
;   +0:  the record (LIST format, 64 bytes)
;   +64: the sort key, 32 bytes: byte 0 = 0 folder / $10 file, then the
;        name normalised for sorting (ASCII upper case, hiragana as
;        katakana, fullwidth ASCII as ASCII), 0-padded
; dir_sort makes the order in save SRAM page SRT_PAGE ($6000: 2 bytes per
; position = entry number): a bottom-up merge sort on the keys (stable, so
; equal keys keep the directory order), or the directory order (sort mode
; SD). load_window copies the records of window win_no to LIST.

MAXN     = 2048
SRT_PAGE = 10               ; save SRAM page of the order (BIOS boot data
                            ; only, free while the menu runs)
SRT_A    = $60              ; order (high byte of the address)
SRT_B    = $70              ; merge buffer
SRT_SAVE = $7FFC            ; page 8: sort mode, mode ^ $A5 (kept)

SM_AZ    = 0                ; sort modes
SM_ZA    = 1
SM_SD    = 2

KHEAD    = 16               ; key bytes kept per merge head
KA       = $0680            ; merge: key heads
KB       = $0690
TA       = $06A0            ; tie: the other 16 bytes
TB       = $06B0
s_w      = $06C0            ; 2
s_left   = $06C2            ; 2
s_mid    = $06C4            ; 2
s_right  = $06C6            ; 2
s_ra     = $06C8            ; 2
s_rb     = $06CA            ; 2
s_sb     = $06CC
s_db     = $06CD
s_e      = $06CE            ; 2: entry number
s_t      = $06E0            ; 2 (KC_STGT: used only in kc_load)

; A = PRG RAM page at $4800
prg_sel:
    ldx #FPGA_PRG_PAGE
    stx N8_IDX
    sta N8_DAT
    rts

; slot of entry s_e: its PRG RAM page mapped, kc_q = its record
rec_loc:
    lda s_e+1
    asl
    asl
    asl
    asl
    sta s_t
    lda s_e
    lsr
    lsr
    lsr
    lsr
    ora s_t
    jsr prg_sel
    lda s_e
    and #15
    lsr
    ora #$48
    sta kc_q+1
    lda #0
    ror
    sta kc_q
    rts

; kc_q = key of entry s_e (page mapped)
key_loc:
    jsr rec_loc
    lda kc_q
    ora #64
    sta kc_q
    rts

; dir_load: the record of entry d_total is at (rec): its key at (rec) + 64
ds_key:
    ldy #REC_ATTR
    lda (rec),y
    and #$10
    beq :+
    inc nfold
    bne :+
    inc nfold+1
:   lda lfn_ok              ; long name in namebuf, or the 8.3 name: copy it
    beq @sfn
    lda namebuf
    bne @have
@sfn:
    ldy #0
:   lda (rec),y
    sta namebuf,y
    beq @have
    iny
    cpy #13
    bne :-
@have:
    lda rec
    ora #64
    sta kc_q
    lda rec+1
    sta kc_q+1
    ldy #REC_ATTR
    lda (rec),y
    ldy #0
    and #$10
    eor #$10                ; folders first
    sta (kc_q),y
    iny
    ldx #0
@l: cpy #32
    bcs @r
    lda namebuf,x
    bne @fb1
    jmp @pad
@fb1:
    bmi @w
    cmp #'a'
    bcc :+
    cmp #'z'+1
    bcs :+
    and #$DF
:   sta (kc_q),y
    iny
    inx
    bne @l
@r: rts
@w: sta s_t
    lda namebuf+1,x
    sta s_t+1
    inx
    inx
    lda s_t
    cmp #KC_LEAD0           ; low byte 0: block, 0
    bne @w2
    lda s_t+1
    sec
    sbc #1
    ora #$80
    jsr @emit
    lda #0
    jsr @emit
    jmp @l
@w2:
    cmp #KC_HANGUL          ; 3 bytes, in order
    bne @w5
    jsr @emit
    lda s_t+1
    jsr @emit
    lda namebuf,x
    bne @fb2
    jmp @pad
@fb2:
    inx
    jsr @emit
    jmp @l
@w5:
    cmp #$DB                ; Latin-1 letters -> base letter (E = E acute)
    bne @w6
    lda s_t+1
    cmp #$C0
    bcc @raw
    stx s_t
    tax
    lda lat_fold-$C0,x
    ldx s_t
    jsr @emit
    jmp @l
@w6:
    cmp #$DF                ; Cyrillic lowercase -> capital
    bne @w7
    lda s_t+1
    cmp #$30
    bcc @raw
    cmp #$50
    bcs :+
    sbc #$1F                ; (carry clear: - $20)
    bne @wst
:   cmp #$60
    bcs @raw
    sbc #$4F                ; (carry clear: - $50)
    jmp @wst
@w7:
    cmp #$DE                ; Greek lowercase -> capital
    bne @w8
    lda s_t+1
    cmp #$C2
    bne :+
    lda #$A3                ; final sigma
    bne @wst
:   cmp #$B1
    bcc @raw
    cmp #$CA
    bcs @raw
    sbc #$1F                ; (carry clear: - $20)
@wst:
    sta s_t+1
    jmp @raw
@w8:
    cmp #$80                ; hiragana -> katakana
    bne @w3
    lda s_t+1
    cmp #$41
    bcc @raw
    cmp #$97
    bcs @raw
    adc #$60
    sta s_t+1
    bne @raw
@w3:
    cmp #$81                ; fullwidth ASCII -> ASCII
    bne @raw
    lda s_t+1
    cmp #$01
    bcc @raw
    cmp #$5F
    bcs @raw
    adc #$20
    jsr upcase
    jsr @emit
    jmp @l
@raw:
    lda s_t
    jsr @emit
    lda s_t+1
    jsr @emit
    jmp @l
@emit:
    cpy #32
    bcs :+
    sta (kc_q),y
    iny
:   rts
@pad:
    lda #0
@p: cpy #32
    bcc @fb3
    jmp @r
@fb3:
    sta (kc_q),y
    iny
    bne @p
    rts

; ---------------------------------------------------------------- sort
; order of the d_total entries by srt_mode -> SRT_PAGE $6000
dir_sort:
    jsr ds_sorting
    lda #SRT_PAGE
    jsr sram_page
    lda #0                  ; identity
    sta s_e
    sta s_e+1
    sta src
    lda #SRT_A
    sta src+1
@id:
    lda s_e
    cmp d_total
    lda s_e+1
    sbc d_total+1
    bcs @idd
    ldy #0
    lda s_e
    sta (src),y
    iny
    lda s_e+1
    sta (src),y
    jsr src2
    inc s_e
    bne @id
    inc s_e+1
    bne @id
@idd:
    lda srt_mode
    cmp #SM_SD
    beq @out
    jsr already_sorted      ; copied in name order (often): nothing to do
    bcc @out
    lda #SRT_A
    sta s_sb
    lda #SRT_B
    sta s_db
    lda #1
    sta s_w
    lda #0
    sta s_w+1
@pass:
    lda s_w                 ; w >= N: sorted
    cmp d_total
    lda s_w+1
    sbc d_total+1
    bcs @done
    jsr merge_pass
    jsr ds_pass
    lda s_sb
    ldx s_db
    sta s_db
    stx s_sb
    asl s_w
    rol s_w+1
    jmp @pass
@done:
    lda s_sb
    cmp #SRT_A
    beq @out
    lda #0                  ; result in the buffer: copy back (4 KB)
    sta src
    sta dst
    lda #SRT_B
    sta src+1
    lda #SRT_A
    sta dst+1
    ldx #16
    ldy #0
@cp:
    lda (src),y
    sta (dst),y
    iny
    bne @cp
    inc src+1
    inc dst+1
    dex
    bne @cp
@out:
    lda #SRAM_MENU
    jmp sram_page

; carry clear: the directory order is already the sorted order
already_sorted:
    lda #0
    sta src
    sta rec
    lda #SRT_A
    sta src+1
    sta rec+1
    jsr rec2
    lda d_total             ; s_ra = N - 1 comparisons
    sec
    sbc #1
    sta s_ra
    lda d_total+1
    sbc #0
    sta s_ra+1
    bcc @yes                ; (N = 0)
@l: lda s_ra
    ora s_ra+1
    beq @yes
    jsr load_ka
    jsr load_kb
    jsr cmp_keys            ; (equal keys: carry clear, order kept)
    bcs @no
    jsr src2
    jsr rec2
    lda s_ra
    bne :+
    dec s_ra+1
:   dec s_ra
    jmp @l
@yes:
    clc
    rts
@no:
    sec
    rts

src2:
    lda src
    clc
    adc #2
    sta src
    bcc :+
    inc src+1
:   rts
rec2:
    lda rec
    clc
    adc #2
    sta rec
    bcc :+
    inc rec+1
:   rts
dst2:
    lda dst
    clc
    adc #2
    sta dst
    bcc :+
    inc dst+1
:   rts

; A:X (lo, hi) -> pointer at base s_sb/s_db (Y = base) + 2 * value, in s_t
pos_ptr:
    sta s_t
    stx s_t+1
    asl s_t
    rol s_t+1
    tya
    clc
    adc s_t+1
    sta s_t+1
    rts

; one merge pass: runs of s_w from s_sb into s_db
merge_pass:
    lda #0
    sta s_left
    sta s_left+1
@blk:
    lda s_left              ; left >= N: pass done
    cmp d_total
    lda s_left+1
    sbc d_total+1
    bcc :+
    rts
:   lda s_left              ; mid = min(left + w, N)
    clc
    adc s_w
    sta s_mid
    lda s_left+1
    adc s_w+1
    sta s_mid+1
    jsr @clamp_mid
    lda s_mid               ; right = min(mid + w, N)
    clc
    adc s_w
    sta s_right
    lda s_mid+1
    adc s_w+1
    sta s_right+1
    jsr @clamp_right
    lda s_mid               ; ra = mid - left, rb = right - mid
    sec
    sbc s_left
    sta s_ra
    lda s_mid+1
    sbc s_left+1
    sta s_ra+1
    lda s_right
    sec
    sbc s_mid
    sta s_rb
    lda s_right+1
    sbc s_mid+1
    sta s_rb+1
    lda s_left              ; pointers
    ldx s_left+1
    ldy s_sb
    jsr pos_ptr
    lda s_t
    sta src
    lda s_t+1
    sta src+1
    lda s_mid
    ldx s_mid+1
    ldy s_sb
    jsr pos_ptr
    lda s_t
    sta rec
    lda s_t+1
    sta rec+1
    lda s_left
    ldx s_left+1
    ldy s_db
    jsr pos_ptr
    lda s_t
    sta dst
    lda s_t+1
    sta dst+1
    lda s_rb
    ora s_rb+1
    bne @two
    jsr @rest_a             ; no second run: copy
    jmp @nxt
@two:
    jsr load_ka
    jsr load_kb
@m: jsr cmp_keys
    bcs @tb
    ldy #0                  ; take A
    lda (src),y
    sta (dst),y
    iny
    lda (src),y
    sta (dst),y
    jsr src2
    jsr dst2
    lda s_ra
    bne :+
    dec s_ra+1
:   dec s_ra
    lda s_ra
    ora s_ra+1
    beq @a_out
    jsr load_ka
    jmp @m
@a_out:
    jsr @rest_b
    jmp @nxt
@tb:
    ldy #0                  ; take B
    lda (rec),y
    sta (dst),y
    iny
    lda (rec),y
    sta (dst),y
    jsr rec2
    jsr dst2
    lda s_rb
    bne :+
    dec s_rb+1
:   dec s_rb
    lda s_rb
    ora s_rb+1
    beq @b_out
    jsr load_kb
    jmp @m
@b_out:
    jsr @rest_a
@nxt:
    lda s_right
    sta s_left
    lda s_right+1
    sta s_left+1
    jmp @blk

@rest_a:                    ; s_ra entries from (src) to (dst)
    lda s_ra
    ora s_ra+1
    beq @ret
    ldy #0
    lda (src),y
    sta (dst),y
    iny
    lda (src),y
    sta (dst),y
    jsr src2
    jsr dst2
    lda s_ra
    bne :+
    dec s_ra+1
:   dec s_ra
    jmp @rest_a
@rest_b:
    lda s_rb
    ora s_rb+1
    beq @ret
    ldy #0
    lda (rec),y
    sta (dst),y
    iny
    lda (rec),y
    sta (dst),y
    jsr rec2
    jsr dst2
    lda s_rb
    bne :+
    dec s_rb+1
:   dec s_rb
    jmp @rest_b
@ret:
    rts

@clamp_mid:
    lda s_mid
    cmp d_total
    lda s_mid+1
    sbc d_total+1
    bcc :+
    lda d_total
    sta s_mid
    lda d_total+1
    sta s_mid+1
:   rts
@clamp_right:
    lda s_right
    cmp d_total
    lda s_right+1
    sbc d_total+1
    bcc :+
    lda d_total
    sta s_right
    lda d_total+1
    sta s_right+1
:   rts

; key heads: entry at (src) -> KA, entry at (rec) -> KB (first KHEAD bytes)
load_ka:
    ldy #0
    lda (src),y
    sta s_e
    iny
    lda (src),y
    sta s_e+1
    jsr key_loc
    ldy #KHEAD-1
@c: lda (kc_q),y
    sta KA,y
    dey
    bpl @c
    rts
load_kb:
    ldy #0
    lda (rec),y
    sta s_e
    iny
    lda (rec),y
    sta s_e+1
    jsr key_loc
    ldy #KHEAD-1
@c: lda (kc_q),y
    sta KB,y
    dey
    bpl @c
    rts

; carry clear: key A <= key B
cmp_keys:
    ldx #0
@l: lda KA,x
    cmp KB,x
    bne @r
    inx
    cpx #KHEAD
    bne @l
    ldy #0                  ; first KHEAD bytes equal: the rest
    lda (src),y
    sta s_e
    iny
    lda (src),y
    sta s_e+1
    jsr key_loc
    ldy #31
@ta:
    lda (kc_q),y
    sta TA-KHEAD,y
    dey
    cpy #KHEAD
    bcs @ta
    ldy #0
    lda (rec),y
    sta s_e
    iny
    lda (rec),y
    sta s_e+1
    jsr key_loc
    ldy #31
@tb:
    lda (kc_q),y
    sta TB-KHEAD,y
    dey
    cpy #KHEAD
    bcs @tb
    ldx #0
@l2:
    lda TA,x
    cmp TB,x
    bne @r
    inx
    cpx #32-KHEAD
    bne @l2
    clc                     ; equal: A first (stable)
@r: rts

; ---------------------------------------------------------------- windows
; s_e = entry at list position s_t (sort mode applied)
pos_entry:
    lda srt_mode
    cmp #SM_ZA
    bne @get
    lda s_t                 ; Z-A: files reversed, folders stay first
    cmp nfold
    lda s_t+1
    sbc nfold+1
    bcc @get
    lda d_total             ; p' = N - 1 + nfold - p
    clc
    adc nfold
    tax
    lda d_total+1
    adc nfold+1
    tay
    txa
    sec
    sbc #1
    tax
    tya
    sbc #0
    tay
    txa
    sec
    sbc s_t
    sta s_t
    tya
    sbc s_t+1
    sta s_t+1
@get:
    lda #SRT_PAGE
    jsr sram_page
    lda s_t
    asl
    sta src
    lda s_t+1
    rol
    clc
    adc #SRT_A
    sta src+1
    ldy #0
    lda (src),y
    sta s_e
    iny
    lda (src),y
    sta s_e+1
    lda #SRAM_MENU
    jmp sram_page

; LIST = the records of window win_base: dcount of them, order = identity
load_window:
    lda d_total
    sec
    sbc win_base
    tax
    lda d_total+1
    sbc win_base+1
    bne @full
    cpx #MAX_ENTRIES
    bcc @n
@full:
    ldx #MAX_ENTRIES
@n: stx dcount
    lda #0
    sta tmp+3
@l: lda tmp+3
    cmp dcount
    bcs @done
    tax
    sta order,x
    clc
    adc win_base
    sta s_t
    lda win_base+1
    adc #0
    sta s_t+1
    jsr pos_entry
    jsr rec_loc
    lda tmp+3
    jsr rec_addr
    ldy #63
@c: lda (kc_q),y
    sta (rec),y
    dey
    bpl @c
    inc tmp+3
    bne @l
@done:
    lda #0
    sta err
    clc
    rts

; list position s_t (0 .. d_total-1) -> window, sel, top; LIST loaded
goto_pos:
    lda #0
    sta win_no
    sta win_base
    sta win_base+1
@w: lda s_t                 ; s_t >= win_base + 127: next window
    sec
    sbc win_base
    tax
    lda s_t+1
    sbc win_base+1
    bne @adv
    cpx #MAX_ENTRIES
    bcc @in
@adv:
    lda win_base
    clc
    adc #MAX_ENTRIES
    sta win_base
    bcc :+
    inc win_base+1
:   inc win_no
    jmp @w
@in:
    stx sel
    txa
    pha
    jsr load_window
    pla
    sta sel
    lda #0
    sta top
    jmp fix_top

; sort mode kept in page 8 (survives power-off)
srt_load:
    lda SRT_SAVE
    cmp #3
    bcs @def
    eor #$A5
    cmp SRT_SAVE+1
    bne @def
    lda SRT_SAVE
    sta srt_mode
    rts
@def:
.ifdef SORT_SD
    lda #SM_SD
.else
    lda #SM_AZ
.endif
    sta srt_mode
    rts
srt_store:
    lda srt_mode
    sta SRT_SAVE
    eor #$A5
    sta SRT_SAVE+1
    rts

; Select + Up / Down: next / previous sort mode, the cursor stays on its entry
srt_cycle:
    pha
    lda #0                  ; entry under the cursor (old mode)
    sta s_e
    sta s_e+1
    lda d_total
    ora d_total+1
    beq :+
    jsr cur_pos
    jsr pos_entry
:   pla
    clc
    adc srt_mode
    bpl :+
    lda #SM_SD
:   cmp #3
    bcc :+
    lda #SM_AZ
:   sta srt_mode
    jsr srt_store
    lda d_total
    ora d_total+1
    beq @redraw
    lda s_e
    pha
    lda s_e+1
    pha
    jsr dir_sort
    pla                     ; find the entry again
    sta s_e+1
    sta tmp+1
    pla
    sta s_e
    sta tmp
    lda #0
    sta s_t
    sta s_t+1
@f: lda s_t
    cmp d_total
    lda s_t+1
    sbc d_total+1
    bcs @first
    lda s_t
    pha
    lda s_t+1
    pha
    jsr pos_entry
    pla
    sta s_t+1
    pla
    sta s_t
    lda s_e
    cmp tmp
    bne @nx
    lda s_e+1
    cmp tmp+1
    beq @go
@nx:
    inc s_t
    bne @f
    inc s_t+1
    bne @f
@first:
    lda #0
    sta s_t
    sta s_t+1
@go:
    jsr goto_pos
@redraw:
    jmp redraw

; s_t = list position of the cursor (win_base + sel)
cur_pos:
    lda win_base
    clc
    adc sel
    sta s_t
    lda win_base+1
    adc #0
    sta s_t+1
    rts

; Texts shown while a folder is read and sorted, prepared as tiles before
; dir_load (which needs SECBUF, so no text can be read from the language
; page then): DSBUF+0 "READ %", +DS_SO "SORTING" (18 wide), +DS_LD
; "LOADING % FILES", each 0-terminated; "%" is d_total. DSBUF = KC_ROW and
; KC_STG (not used while a folder is read).
DSBUF = KC_ROW
DS_SO = 19
DS_LD = 38
ds_prep:
    lda #T_LD_FILES
    jsr tx_group
    lda #T_SORTING
    jsr tx_group
    lda #T_POS_READ
    jsr tx_group
    lda #$FF                ; "%" kept as it is
    sta tx_num+1
    lda #T_LD_FILES
    jsr tx_prep
    ldx #DS_LD
    jsr @cp
    lda #18
    sta tx_w
    lda #T_SORTING
    jsr tx_prep
    jsr tx_pad
    ldx #DS_SO
    jsr @cp
    lda #T_POS_READ
    jsr tx_prep
    ldx #0
@cp:
    ldy #0
@c: cpy tx_cnt
    beq @z
    lda KC_ROW,y
    sta DSBUF,x
    inx
    iny
    bne @c
@z: lda #0
    sta DSBUF,x
    rts

; tiles DSBUF+Y to PPUDATA ("%": d_total without leading spaces)
ds_put:
    lda DSBUF,y
    beq @r
    cmp #'%'
    bne @o
    tya
    pha
    lda #$80
    sta pd_ns
    lda d_total
    ldx d_total+1
    jsr putdec
    lda #0
    sta pd_ns
    pla
    tay
    bne @n
@o: sta PPUDATA
@n: iny
    bne ds_put
@r: rts

; row 2: "READ n" while a big folder is read, "SORTING" before the sort
; (in vblank; ptr kept: dir_load's entry pointer)
ds_progress:
    lda ptr
    pha
    lda ptr+1
    pha
    jsr vwait
    lda #2
    ldx #13
    jsr gotoxy
    ldy #0
    jsr ds_put
    lda #' '
    sta PPUDATA
    sta PPUDATA
    jsr fix_scroll
    jsr vwait               ; and in the middle of the list, big enough to
    lda #DS_MSG_ROW         ; see that the menu is working
    ldx #6
    jsr gotoxy
    lda #' '
    sta PPUDATA
    ldy #DS_LD
    jsr ds_put
    lda #' '
    sta PPUDATA
    sta PPUDATA
    jsr fix_scroll
    pla
    sta ptr+1
    pla
    sta ptr
    rts

ds_sorting:
    lda d_total+1
    bne :+
    lda d_total
    bpl @r
:   lda srt_mode
    cmp #SM_SD
    beq @r
    jsr vwait
    lda #2
    ldx #13
    jsr gotoxy
    ldy #DS_SO
    jsr ds_put
    jsr fix_scroll
    jsr vwait
    lda #DS_MSG_ROW
    ldx #6
    jsr gotoxy
    lda #' '
    sta PPUDATA
    ldy #DS_SO
    jsr ds_put
    lda #' '
    sta PPUDATA
    sta PPUDATA
    sta PPUDATA
    sta PPUDATA
    sta PPUDATA
    sta PPUDATA
    lda #0
    sta s_dots
    jmp fix_scroll
@r: rts

; after each merge pass: one more dot after SORTING (about 11 for 2000)
DS_MSG_ROW = 15
s_dots   = $06FF            ; (RAMC end: free while the menu runs)
ds_pass:
    jsr vwait
    lda s_dots
    cmp #10
    bcs :+
    inc s_dots
:   clc
    adc #7 + 9
    tax
    lda #DS_MSG_ROW
    jsr gotoxy
    lda #'.'
    sta PPUDATA
    jmp fix_scroll

; ---------------------------------------------------------------- jump
; Select + Left / Right: to the first entry of the previous / next initial
; (A-Z, digits, other signs, each kana row a-ka-sa-..., each kanji block;
; the folders are one group)
j_c0     = $06FD
j_c1     = $06FE

; A:X = initial class of list position s_t (s_t kept)
cls_of:
    lda s_t
    pha
    lda s_t+1
    pha
    jsr pos_entry
    jsr key_loc
    pla
    sta s_t+1
    pla
    sta s_t
    ldy #0
    lda (kc_q),y
    bne :+
    tax                     ; folder
    rts
:   iny
    lda (kc_q),y
    bmi @wide
    ldx #0
    cmp #'A'
    bcc @sign
    cmp #'Z'+1
    bcc @r
@sign:
    cmp #'0'
    bcc @s
    cmp #'9'+1
    bcs @s
    lda #'0'
    rts
@s: lda #'!'
@r: rts
@wide:
    cmp #$80
    bne @blk
    iny
    lda (kc_q),y
    cmp #$A1
    bcc @own
    ldx #0
:   cmp kana_rows,x
    bcc @row
    inx
    bne :-
@row:
    lda #$80
    rts
@own:
    tax
    lda #$80
    rts
@blk:
    ldx #0
    rts
lat_fold:                   ; U+00C0-00FF
    .byte "AAAAAAACEEEEIIII", "DNOOOOO", $D7, "OUUUUYTS"
    .byte "AAAAAAACEEEEIIII", "DNOOOOO", $F7, "OUUUUYTY"
kana_rows:
    .byte $AB, $B5, $BF, $CA, $CF, $DE, $E3, $E9, $EE, $F4, $FF

; carry set when list position s_t is past the end
pos_end:
    lda s_t
    cmp d_total
    lda s_t+1
    sbc d_total+1
    rts

jump_next:
    jsr cur_pos
    jsr cls_of
    sta j_c0
    stx j_c1
@l: inc s_t
    bne :+
    inc s_t+1
:   jsr pos_end
    bcs @r
    jsr cls_of
    cmp j_c0
    bne @go
    cpx j_c1
    beq @l
@go:
    jsr goto_pos
    jmp redraw
@r: rts

jump_prev:
    jsr cur_pos
    lda s_t
    ora s_t+1
    beq @r
    lda s_t                 ; q = p - 1, back to the start of its group
    bne :+
    dec s_t+1
:   dec s_t
    jsr cls_of
    sta j_c0
    stx j_c1
@l: lda s_t
    ora s_t+1
    beq @go
    lda s_t
    bne :+
    dec s_t+1
:   dec s_t
    jsr cls_of
    cmp j_c0
    bne @back
    cpx j_c1
    beq @l
@back:
    inc s_t                 ; one too far
    bne @go
    inc s_t+1
@go:
    jsr goto_pos
    jmp redraw
@r: rts
