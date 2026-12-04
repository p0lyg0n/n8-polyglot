; FDS bus probe (build with FDSPROBE=1): runs instead of the FDS BIOS and
; shows, every frame, what the CPU reads from the core's disk registers.
; For consoles that may keep reads of $4030-$4033 from the cartridge.
; fds.s copies this block to PRG SRAM $00000 (CPU $6000) and points the
; BIOS reset vector at it. Screen (hex, columns 2/7/12/17/22):
;   row  6  4030 4031 4032 4033 5720     addresses
;   row  8  values read this frame       ($5720 = core stub byte, $A0 expected)
;   row 12  4032 OR of all reads, 4032 AND of all reads
;   row 14  controller bits (A B Sel St U D L R = $80 ... $01)
;   row 16  frame counter
; Select + Down held ~1 s makes the core eject the disk: $4032 bit 0 should
; then read 1 for a while (OR row shows it once seen).

PR_V   = $0300              ; 5 values
PR_OR  = $0305
PR_AND = $0306
PR_PAD = $0307
PR_CNT = $0308              ; 2 bytes
PR_T   = $030A

fdsprobe_src:
.org $6000
pr_start:
    sei
    cld
    ldx #$FF
    txs
    lda #0
    sta $2000
    sta $2001
    bit $2002
@v1:
    bit $2002
    bpl @v1
@v2:
    bit $2002
    bpl @v2
    lda #0                  ; CHR RAM: tiles 0-15 hex digits, 16 blank
    sta $2006
    sta $2006
    ldx #0
@f: lda pr_font,x
    sta $2007
    inx
    bne @f
    ldx #16
    lda #0
@b: sta $2007
    dex
    bne @b
    lda #$3F                ; palette: black, white
    sta $2006
    lda #0
    sta $2006
    ldx #0
@p: lda #$0F
    sta $2007
    lda #$30
    sta $2007
    sta $2007
    sta $2007
    inx
    cpx #8
    bne @p
    lda #$20                ; both nametables blank ($2000-$27FF)
    sta $2006
    lda #0
    sta $2006
    ldy #8
    ldx #0
@n: lda #16                 ; (attribute bytes too: all palettes alike)
    sta $2007
    inx
    bne @n
    dey
    bne @n
    ldx #0                  ; address labels, row 6
@l: lda pr_lbl,x
    cmp #$FF
    beq @ld
    pha
    lda #$20
    sta $2006
    pla
    sta $2006               ; (low byte: row 6 = $C0 + column)
    inx
    lda pr_lbl,x
    sta $2007
    inx
    lda pr_lbl,x
    sta $2007
    inx
    lda pr_lbl,x
    sta $2007
    inx
    lda pr_lbl,x
    sta $2007
    inx
    bne @l
@ld:
    lda #0
    sta PR_OR
    sta PR_CNT
    sta PR_CNT+1
    lda #$FF
    sta PR_AND
pr_loop:
    lda $4030
    sta PR_V
    lda $4031
    sta PR_V+1
    lda $4032
    sta PR_V+2
    lda $4033
    sta PR_V+3
    lda $5720
    sta PR_V+4
    lda PR_V+2
    ora PR_OR
    sta PR_OR
    lda PR_V+2
    and PR_AND
    sta PR_AND
    lda #1                  ; controller (the core reads along: manual eject)
    sta $4016
    lda #0
    sta $4016
    ldx #8
@j: lda $4016
    lsr
    rol PR_PAD
    dex
    bne @j
    inc PR_CNT
    bne :+
    inc PR_CNT+1
:
@w: bit $2002
    bpl @w
    ldx #0                  ; row 8: the five values
@r8:
    lda #$21
    sta $2006
    lda pr_col,x
    ora #$00                ; row 8 = $2100 + column
    sta $2006
    lda PR_V,x
    jsr pr_hex
    inx
    cpx #5
    bne @r8
    lda #$21                ; row 12 col 12 / 17: OR, AND of $4032
    sta $2006
    lda #$8C
    sta $2006
    lda PR_OR
    jsr pr_hex
    lda #$21
    sta $2006
    lda #$91
    sta $2006
    lda PR_AND
    jsr pr_hex
    lda #$21                ; row 14 col 2: controller
    sta $2006
    lda #$C2
    sta $2006
    lda PR_PAD
    jsr pr_hex
    lda #$22                ; row 16 col 2: frame counter
    sta $2006
    lda #$02
    sta $2006
    lda PR_CNT+1
    jsr pr_hex
    lda PR_CNT
    jsr pr_hex
    lda #0
    sta $2005
    sta $2005
    sta $2000
    lda #$0A
    sta $2001
    jmp pr_loop

pr_hex:
    pha
    lsr
    lsr
    lsr
    lsr
    sta $2007
    pla
    and #$0F
    sta $2007
    rts

pr_col: .byte 2, 7, 12, 17, 22
pr_lbl: .byte $C2, 4, 0, 3, 0
        .byte $C7, 4, 0, 3, 1
        .byte $CC, 4, 0, 3, 2
        .byte $D1, 4, 0, 3, 3
        .byte $D6, 5, 7, 2, 0
        .byte $FF
pr_font:
    .incbin "font.chr", $300, $A0      ; '0'-'9'
    .incbin "font.chr", $410, $60      ; 'A'-'F'
.reloc
fdsprobe_end:
