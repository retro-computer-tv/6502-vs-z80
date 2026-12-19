; sumdefs.inc: race 6 (add 1,024 sixteen-bit numbers into a 24-bit total) for the 6502, everything but the job.
; The numbers are sum.bin (little-endian) at DATA, the same address on both machines; the
; total is left in t0, t1, t2 (low to high) and checked against 8,644,966.
DATA    = $2000
t0      = $70
t1      = $71
t2      = $72
dp      = $73

race_init:
race_pre:
        rts

        subroutine
race_check:
        lda t0
        sta OUT
        lda t1
        sta OUT+1
        lda t2
        sta OUT+2
        lda t0
        cmp #<8644966
        bne .bad
        lda t1
        cmp #>8644966
        bne .bad
        lda t2
        cmp #[8644966>>16]
        bne .bad
        lda #1
        sta STATUS
        rts
.bad    lda #$FF
        sta STATUS
        rts

        subroutine
race_report:
        jsr pstr
        dc.b 13,"TOTAL ",0
        lda t0
        sta NUM
        lda t1
        sta NUM+1
        lda t2
        sta NUM+2
        lda #0
        sta NUM+3
        jmp print_u32
