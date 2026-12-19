; Race 6, way (c), the stack: interrupts off, the stack pointer on the numbers, and for each number POP DE (10),
; ADD HL,DE (11), ADC A,B with B = 0 (4: the carry into the third byte, in A): 25 T-states a number, all 1,024
; unrolled (3,072 bytes of code). Reading data with POP, interrupts off, is the period's stack method (Sinclair
; User 73, April 1988: "move the stack pointer to the start of your table and POP the values off it, having
; disabled interrupts first").
    DEVICE ZXSPECTRUM48
    INCLUDE "sumdefs.asm"
SELF_OK     EQU 0
race_title:
    call pstr
    db "Add 1024 16-bit numbers,",13,"way (c): POP, ADD HL,DE",13,0
    ret

job:
job_begin:
    di
    ld (saved_sp),sp
    ld sp,NUMS
    ld hl,0
    xor a
    ld b,a
    DUP COUNT
    pop de
    add hl,de
    adc a,b
    EDUP
    ld sp,(saved_sp)
    ld (total),hl
    ld (total+2),a
job_end:
    ret
saved_sp:
    dw 0

    INCLUDE "sumtail.asm"
