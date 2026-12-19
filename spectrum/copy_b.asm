; Race 1, way (b), the idiomatic way: LDIR, the Z80's block copy (21 T-states a byte, 16 for the last).
    DEVICE ZXSPECTRUM48
    INCLUDE "copydefs.asm"
SELF_OK     EQU 1
    ORG RACE_ORG
race_title:
    call pstr
    db "Copy 6144 bytes, way (b)",13,"LDIR",13,0
    ret

job:
job_begin:
    ld hl,SRC
    ld de,DST
    ld bc,LEN
    ldir
job_end:
    ret

    INCLUDE "copycommon.asm"
    ASSERT $ <= SRC
    ORG SRC
    IFDEF SCREENCOPY
    INCBIN "picture.bin"
    ELSE
    INCBIN "copy.bin"
    ENDIF
race_end:
    INCLUDE "race.asm"
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
