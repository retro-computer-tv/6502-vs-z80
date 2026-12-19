; Race 6, way (c), fast: two passes, each a loop unrolled across the eight pages (X steps 2 at a time through a
; page, ADC abs,X reading the same place in every page). Pass 1 adds the 1,024 low bytes in the accumulator, a carry
; out of it adding 1 to t1:t2 (256 each); pass 2 adds the 1,024 high bytes to t1, held in the accumulator, a carry
; out adding 1 to t2. No period source was found for this arrangement; its parts (unrolling, indexed loops over
; pages) are the period's.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "sumdefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "SUM 1024 16-BIT NUMBERS, WAY C",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda #0
        sta t1
        sta t2
        tax
        clc
.lo
        include "sum_lo.inc"
        inx
        inx
        beq .lodone
        jmp .lo
.lodone sta t0
        lda t1
        ldx #0
        clc
.hi
        include "sum_hi.inc"
        inx
        inx
        bne .hi
        sta t1
job_end:
        nop
        rts

        include "vars.inc"
        org DATA
        incbin "sum.bin"
