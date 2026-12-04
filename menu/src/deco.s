; Decorations of the file list: four swaying flowers and a chick walking
; between them on the header row (sprites, pattern table $1000, tiles 1-4).
; deco_tick (every poll_joy, in vblank) writes sprites 0-4 through OAMADDR /
; OAMDATA; show_deco shows the list with sprites, show (other screens)
; without.

OAMADDR = $2003
OAMDATA = $2004
deco_t  = $061F             ; frame counter (LFNBUF: a jump when a folder is
                            ; read does no harm)
DECO_Y  = 7                 ; row 1
DECO_X  = 184

; sprite tiles to CHR $1010 (rendering off), all 64 sprites hidden
deco_upload:
    lda PPUSTATUS
    lda #$10
    sta PPUADDR
    lda #$10
    sta PPUADDR
    ldx #0
@t: lda deco_tiles,x
    sta PPUDATA
    inx
    cpx #4 * 16
    bne @t
deco_hide:
    lda #0
    sta OAMADDR
    lda #$F0
    ldx #0
@h: sta OAMDATA
    inx
    bne @h
    rts

deco_tick:
    inc deco_t
    lda #0
    sta OAMADDR
    ldx #0                  ; flowers
@f: lda #DECO_Y
    sta OAMDATA
    lda deco_t              ; sway: every 32 frames, neighbours opposite
    lsr
    lsr
    lsr
    lsr
    lsr
    eor deco_fx,x           ; (bit 0: 0, 1, 0, 1)
    and #1
    clc
    adc #1
    sta OAMDATA
    lda deco_pal,x
    sta OAMDATA
    lda deco_fx,x
    sta OAMDATA
    inx
    cpx #4
    bne @f
    lda #DECO_Y             ; chick: back and forth under the flowers
    sta OAMDATA
    lda deco_t
    and #8
    lsr
    lsr
    lsr
    adc #3
    sta OAMDATA
    lda deco_t
    bmi @left
    lsr
    tax
    lda #3                  ; walking right
    sta OAMDATA
    txa
    jmp @x
@left:
    eor #$FF
    lsr
    tax
    lda #$43                ; walking left (flipped)
    sta OAMDATA
    txa
@x: clc
    adc #DECO_X - 16
    sta OAMDATA
    rts
deco_pal: .byte 0, 1, 2, 0
deco_fx:  .byte DECO_X, DECO_X + 13, DECO_X + 28, DECO_X + 41
; sprite palettes: pink / blue / orange flowers (green stem, yellow
; centre), yellow chick (orange beak and feet, black eye)
spr_palette:
    .byte $0F,$25,$2A,$38, $0F,$21,$2A,$38, $0F,$27,$2A,$30, $0F,$28,$27,$0F
deco_tiles:
    .byte $38,$7C,$38,$00,$00,$00,$00,$00,$00,$10,$00,$10,$30,$68,$16,$10   ; flA
    .byte $1C,$3E,$1C,$00,$00,$00,$00,$00,$00,$08,$00,$10,$68,$16,$1C,$10   ; flB
    .byte $38,$7C,$78,$FE,$FE,$7C,$00,$00,$00,$08,$06,$00,$00,$00,$28,$6C   ; ck1
    .byte $38,$7C,$78,$FE,$FE,$7C,$00,$00,$00,$08,$06,$00,$00,$00,$30,$18   ; ck2
