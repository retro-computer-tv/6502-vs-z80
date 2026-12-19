; Race 6, way (b), the idiomatic way: one loop over the numbers with (zp),Y: add the low byte, add the high byte
; with the carry, carry into the third byte; Y steps two bytes at a time through a page, the pointer moves on a page
; every 128 numbers.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "sumdefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "SUM 1024 16-BIT NUMBERS, WAY B",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda #0
        sta t0
        sta t1
        sta t2
        lda #<DATA
        sta dp
        lda #>DATA
        sta dp+1
        ldx #8
        ldy #0
.loop   clc
        lda (dp),y
        adc t0
        sta t0
        iny
        lda (dp),y
        adc t1
        sta t1
        bcc .nc
        inc t2
.nc     iny
        bne .loop
        inc dp+1
        dex
        bne .loop
job_end:
        nop
        rts

        include "vars.inc"
        org DATA
        incbin "sum.bin"
