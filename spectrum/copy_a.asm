; Race 1, way (a), the manual's way: one byte at a time, as a beginner writes it from the instruction set (Toni
; Baker, Mastering Machine Code on your ZX Spectrum, 1983, starts from LD A,(HL) / LD (DE),A / INC HL / INC DE):
; a 16-bit count in BC, tested with LD A,B / OR C after each byte. 52 T-states a byte in clean memory.
    DEVICE ZXSPECTRUM48
    INCLUDE "copydefs.asm"
SELF_OK     EQU 1
    ORG RACE_ORG
race_title:
    call pstr
    db "Copy 6144 bytes, way (a)",13,"byte loop: LD A,(HL)/LD (DE),A",13,0
    ret

job:
job_begin:
    ld hl,SRC
    ld de,DST
    ld bc,LEN
.l:
    ld a,(hl)
    ld (de),a
    inc hl
    inc de
    dec bc
    ld a,b
    or c
    jr nz,.l
job_end:
    ret

    INCLUDE "copycommon.asm"
    ASSERT $ <= SRC
    ORG SRC
    INCBIN "copy.bin"
race_end:
    INCLUDE "race.asm"
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
