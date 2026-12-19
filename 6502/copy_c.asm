; Race 1, way (c), fastest that fits both machines: the page loop unrolled across all 24 pages. One X loop of 256
; steps; each step copies byte X of every page with absolute indexed addressing (LDA abs,X 4 cycles, never crossing
; a page here; STA abs,X 5), so the loop's own cost is shared by 24 bytes. The loop is longer than a branch reaches,
; so it closes with INX, BEQ, JMP. (A full unroll, LDA abs / STA abs for every byte, is 8 cycles a byte but 36,865
; bytes of code: more than the BBC Micro's free memory.)
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "copydefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "COPY 6144 BYTES, WAY C (UNROLLED)",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        ldx #0
.loop
PG      SET 0
        REPEAT COUNT/256
        lda SRC+PG*256,x
        sta DST+PG*256,x
PG      SET PG+1
        REPEND
        inx
        beq .done
        jmp .loop
.done
job_end:
        nop
        rts

        include "vars.inc"
        org SRC
        incbin "copy.bin"
