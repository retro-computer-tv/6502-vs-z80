; loop.asm: one long loop with nothing in it but counting, 7,259,854 cycles by the 6502's own instruction timings
; (22 x 256 x 256 passes of DEX/BNE and the loops around them), timed by the machine's own clock. On the C64,
; RUN times it with the screen blanked (SYS 4096) and then on (SYS 4112), to show what the screen costs.
; CFG_VAR 0 instead runs a short span: LDA CFG_VAR, BNE (not taken), ten NOPs, LDX #200 / DEX / BNE, JMP:
;   4 + 2 + 20 + 2 + (200 x 5 - 1) + 3 = 1,030 cycles.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "CALIBRATION",0
        rts

race_init:
race_pre:
race_report:
        rts

race_check:
        lda #1
        sta STATUS
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda CFG_VAR
        bne .long
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        ldx #200
.l      dex
        bne .l
        jmp .end
.long   ldy #22
.o      lda #0
        sta $70
.m      ldx #0
.i      dex
        bne .i
        dec $70
        bne .m
        dey
        bne .o
.end
job_end:
        nop
        rts

        include "vars.inc"
