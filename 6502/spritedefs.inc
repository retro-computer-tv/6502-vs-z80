; spritedefs.inc: race 3 (a 16 x 16 masked sprite drawn into the machine's own one-bit bitmap screen) for the 6502,
; everything but the job. The C64's hires bitmap (320 x 200, at $6000 in VIC bank 1, its colour matrix at $5C00) and
; the BBC's MODE 4 (320 x 256 at &5800) are laid out alike: 40 character cells of 8 bytes across a character row
; (320 bytes), each cell's 8 bytes its 8 pixel rows. So pixel (x, y) is in the byte at
;   base + (y >> 3) x 320 + (x AND $FFF8) + (y AND 7), bit 7 - (x AND 7).
; Before each timed draw the screen is filled with the background (pixel rows of $AA on even y, $55 on odd: in this
; layout, even byte offsets $AA, odd $55) and the position set from CFG_VAR (0: x 96, 1: x 99; y 84).
sx      = $70                   ; x, low and high
sy      = $72                   ; y
ptr     = $73
p0      = $73
p1      = $75
p2      = $77
row     = $79
yy      = $7A
t0      = $7B
t1      = $7C
b0      = $7D                   ; one row of picture, three bytes once shifted
m0      = $80                   ; and of mask
xoffl   = $83
xoffh   = $84
sh      = $85
t2      = $86
fp      = $87

        IF MACHINE == 1
SCREEN  = $6000
SCREENSIZE = 8000
        ELSE
SCREEN  = $5800
SCREENSIZE = 10240
        ENDIF

        subroutine
race_init:
        IF MACHINE == 1
        lda $DD00
        and #%11111100
        ora #%00000010
        sta $DD00               ; VIC bank 1: $4000-$7FFF
        lda #$78
        sta $D018               ; colour matrix $5C00, bitmap $6000
        lda #$10                ; white pixels on black
        ldx #0
.col    sta $5C00,x
        sta $5D00,x
        sta $5E00,x
        sta $5EE8,x
        inx
        bne .col
        lda #$3B
        sta $D011               ; bitmap mode, screen on
        ELSE
        ldx #0
.vdu    lda vdu,x
        jsr OSWRCH
        inx
        cpx #vduend-vdu
        bne .vdu
        ENDIF
        rts
        IF MACHINE == 2
vdu     dc.b 22,4,23,1,0,0,0,0,0,0,0,0     ; MODE 4, cursor off
vduend
        ENDIF

        subroutine
race_pre:                       ; the background, and the position
        lda #<SCREEN
        sta fp
        lda #>SCREEN
        sta fp+1
        ldx #>[SCREENSIZE+255]
        ldy #0
.f      lda #$AA
        sta (fp),y
        iny
        lda #$55
        sta (fp),y
        iny
        bne .f
        inc fp+1
        dex
        bne .f
        lda #SPX_A
        ldx CFG_VAR
        beq .a
        lda #SPX_S
.a      sta sx
        lda #0
        sta sx+1
        lda #SPY
        sta sy
        rts

        subroutine
race_check:                    ; the 16 x 3 window after the draw, byte for byte
        lda #0
        sta row
        lda #<EXP_WA
        sta t0
        lda #>EXP_WA
        sta t1
        lda CFG_VAR
        beq .w
        lda #<EXP_WS
        sta t0
        lda #>EXP_WS
        sta t1
.w      clc
        lda sy
        adc row
        tax
        lda sx
        and #$F8
        clc
        adc YLO,x
        sta ptr
        lda sx+1
        adc YHI,x
        sta ptr+1
        ldx #0
.c      txa
        asl
        asl
        asl
        tay
        lda (ptr),y
        sta t2
        stx b0
        lda row
        asl
        adc row
        adc b0
        tay
        lda (t0),y
        cmp t2
        bne .bad
        inx
        cpx #3
        bne .c
        inc row
        lda row
        cmp #16
        bne .w
        lda #1
        sta STATUS
        jmp .show
.bad    lda #$FF
        sta STATUS
.show
        IF MACHINE == 1
        lda #$3B                ; the bitmap on screen for a moment
        sta $D011
        jsr wait_frame
        jsr wait_frame
sprite_shown:
        nop
        jsr wait_frame
        lda #$1B                ; then back to the text screen for the printout
        sta $D011
        lda #$15
        sta $D018
        lda $DD00
        ora #%00000011
        sta $DD00
        ELSE
sprite_shown:
        nop
        ENDIF
        rts

        subroutine
race_report:
        jsr pstr
        dc.b 13,"X ",0
        lda sx
        sta NUM
        lda sx+1
        sta NUM+1
        lda #0
        sta NUM+2
        sta NUM+3
        jsr print_u32
        jsr pstr
        dc.b " Y ",0
        lda sy
        sta NUM
        lda #0
        sta NUM+1
        jsr print_u32
        rts

        include "spriteexp.inc"
