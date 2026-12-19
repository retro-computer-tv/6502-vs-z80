; muldefs.inc: race 2 (multiply 8 x 8 bits to 16, every one of the 65,536 pairs) for the 6502, everything but the
; job and the multiply routine. The job runs a (outer) and b (inner) from 0 to 255, calling the routine for each
; pair; the product is left in prod (low, high). The check, after the timed run, calls the same routine for every
; pair again and keeps a 32-bit sum, a 16-bit XOR and the CRC-32 of the products as little-endian words, all three
; compared with mulexpect.inc.
ma      = $70                   ; a
mb      = $71                   ; b
num1    = $72
prod    = $73                   ; the product, low and high
p1      = $75                   ; quarter-square pointers (way c)
p2      = $77
p3      = $79
p4      = $7B
c0      = $7D                   ; CRC-32, low byte first
s0      = $81                   ; 32-bit sum
x0      = $85                   ; 16-bit XOR
CRCT    = $2800                 ; CRC-32 table, four pages: byte 0 of each entry, byte 1, byte 2, byte 3

        subroutine
race_init:                      ; the CRC-32 table (for the check only), reflected polynomial $EDB88320
        ldx #0
.n      stx c0
        lda #0
        sta c0+1
        sta c0+2
        sta c0+3
        ldy #8
.b      lsr c0+3
        ror c0+2
        ror c0+1
        ror c0
        bcc .nx
        lda c0+3
        eor #$ED
        sta c0+3
        lda c0+2
        eor #$B8
        sta c0+2
        lda c0+1
        eor #$83
        sta c0+1
        lda c0
        eor #$20
        sta c0
.nx     dey
        bne .b
        lda c0
        sta CRCT,x
        lda c0+1
        sta CRCT+$100,x
        lda c0+2
        sta CRCT+$200,x
        lda c0+3
        sta CRCT+$300,x
        inx
        bne .n
        jmp mul_setup

race_pre:
        rts

        subroutine
crc_byte:                       ; CRC-32 of one more byte (A)
        eor c0
        tax
        lda c0+1
        eor CRCT,x
        sta c0
        lda c0+2
        eor CRCT+$100,x
        sta c0+1
        lda c0+3
        eor CRCT+$200,x
        sta c0+2
        lda CRCT+$300,x
        sta c0+3
        rts

        subroutine
race_check:
        lda #$FF
        sta c0
        sta c0+1
        sta c0+2
        sta c0+3
        lda #0
        sta s0
        sta s0+1
        sta s0+2
        sta s0+3
        sta x0
        sta x0+1
        sta ma
.outer  lda #0
        sta mb
.inner  jsr mul_one             ; the routine under test, for (ma, mb)
        clc
        lda s0
        adc prod
        sta s0
        lda s0+1
        adc prod+1
        sta s0+1
        bcc .s
        inc s0+2
        bne .s
        inc s0+3
.s      lda x0
        eor prod
        sta x0
        lda x0+1
        eor prod+1
        sta x0+1
        lda prod
        jsr crc_byte
        lda prod+1
        jsr crc_byte
        inc mb
        bne .inner
        inc ma
        bne .outer
        ldx #3
.fin    lda c0,x
        eor #$FF
        sta OUT+6,x
        lda s0,x
        sta OUT,x
        dex
        bpl .fin
        lda x0
        sta OUT+4
        lda x0+1
        sta OUT+5
        ldx #9
.cmp    lda OUT,x
        cmp EXP_SUM,x
        bne .bad
        dex
        bpl .cmp
        lda #1
        sta STATUS
        rts
.bad    lda #$FF
        sta STATUS
        rts

        subroutine
race_report:
        jsr pstr
        dc.b 13,"SUM OF PRODUCTS ",0
        ldx #3
.c      lda OUT,x
        sta NUM,x
        dex
        bpl .c
        jmp print_u32

        include "mulexpect.inc"
