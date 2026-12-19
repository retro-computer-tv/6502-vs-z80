    ASSERT $ <= DATA
    ORG PRESHIFT
    INCLUDE "preshift.inc"
    ORG YTAB
    INCLUDE "ytable.inc"
    ORG SPRITE
    INCBIN "sprite.bin"
race_end:
    INCLUDE "race.asm"
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
