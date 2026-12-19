    ASSERT $ <= NUMS
    ORG NUMS
    INCBIN "sum.bin"
race_end:
    IFDEF STRIPE
    INCLUDE "stripe.asm"
    ELSE
    INCLUDE "race.asm"
    ENDIF
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
