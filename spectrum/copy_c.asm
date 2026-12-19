; Race 1, way (c), unrolled LDI: 24 LDIs a pass, 256 passes (6,144 = 24 x 256), as Steve Marsden's "Crunching the
; T States" (Your Sinclair 13, January 1987) does it; our pass closes with JP PE (LDI leaves P/V set while BC is not
; zero). 16 T-states a byte for the LDIs, 10 a pass for the jump: 16.42 a byte.
    DEVICE ZXSPECTRUM48
    INCLUDE "copydefs.asm"
SELF_OK     EQU 1
    ORG RACE_ORG
race_title:
    call pstr
    db "Copy 6144 bytes, way (c)",13,"24 LDIs a pass (Marsden 1987)",13,0
    ret

job:
job_begin:
    ld hl,SRC
    ld de,DST
    ld bc,LEN
.l:
    DUP 24
    ldi
    EDUP
    jp pe,.l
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
