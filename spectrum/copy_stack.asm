; Race 1, way (c), the stack copy: interrupts off, the stack pointer moved onto the source and the data POPped
; into eight register pairs (AF, BC, DE, HL and their alternates: 16 bytes), then moved to the end of the
; destination's 16 bytes and PUSHed back in reverse; 384 such blocks, unrolled (9,984 bytes of code). Per 16 bytes:
; LD SP,nn twice (10 each), 8 POPs (10), 8 PUSHes (11), EXX and EX AF,AF' twice (4 each): 204 T-states, 12.75 a
; byte. The period's stack method: Starion (David Webb), "constructed in high memory and transferred onto the
; screen using another version of the Stack method" (Your Spectrum 15, June 1985); POPs off a table, interrupts
; off (Sinclair User 73, April 1988). Clean memory only: 10K of code and 6K of source don't fit in contended RAM.
    DEVICE ZXSPECTRUM48
    INCLUDE "copydefs.asm"
    IF ORDINARY == 1
    DISPLAY "copy_stack: clean memory only"
    ASSERT 0
    ENDIF
SELF_OK     EQU 0
    ORG RACE_ORG
race_title:
    call pstr
    db "Copy 6144 bytes, way (c)",13,"the stack: POP 16, PUSH 16",13,0
    ret

job:
job_begin:
    di
    ld (saved_sp),sp
CHUNK = 0
    DUP LEN/16
    ld sp,SRC+CHUNK*16
    pop af
    pop bc
    pop de
    pop hl
    exx
    ex af,af'
    pop af
    pop bc
    pop de
    pop hl
    ld sp,DST+CHUNK*16+16
    push hl
    push de
    push bc
    push af
    exx
    ex af,af'
    push hl
    push de
    push bc
    push af
CHUNK = CHUNK + 1
    EDUP
    ld sp,(saved_sp)
job_end:
    ret
saved_sp:
    dw 0

    INCLUDE "copycommon.asm"
    ASSERT $ <= SRC
    ORG SRC
    INCBIN "copy.bin"
race_end:
    INCLUDE "race.asm"
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
