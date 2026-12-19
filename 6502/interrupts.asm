; interrupts.asm: the operating system's interrupts and what they cost. The same long loop as loop.asm (7,259,854
; cycles) with interrupts on (CFG_VAR 1: CLI at the start of the job, SEI at its end), the machine otherwise idle as a
; running program leaves it (C64: the KERNAL's 60 Hz CIA 1 interrupt; BBC: MOS 1.20's 100 Hz timer, 50 Hz vertical
; sync and its other sources). The count less the loop's own is what the interrupts took; words.inc prints both.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "INTERRUPT COST: SAME LOOP, IRQ ",0
        lda CFG_VAR
        bne .on
        jsr pstr
        dc.b "OFF",0
        rts
.on     jsr pstr
        dc.b "ON",0
        rts

race_init:
race_pre:
race_report:
        rts

race_check:
        lda #1
        sta STATUS
        rts

        org $1A00
        subroutine
job:
job_begin:
        nop
        lda CFG_VAR
        beq .off
        cli
.off    ldy #22
.o      lda #0
        sta $70
.m      ldx #0
.i      dex
        bne .i
        dec $70
        bne .m
        dey
        bne .o
        sei
job_end:
        nop
        rts

        include "vars.inc"
