; Race 4, way (c), fast: the same algorithm and the same flags, written for speed, interrupts off.
;  - The flags are set with PUSH (Marsden's "PUSH clear", Your Sinclair 13, January 1987: two bytes for 11
;    T-states), 64 PUSHes a pass.
;  - The scan is CPIR with A = 1: the Z80's block search finds the next flag still set (21 T-states a flag passed).
;  - The flags end exactly at the top of a 32K half of the address space, so the strike loop needs no compare:
;    clean, flags 0xE001-0xFFFF, LD (HL),A / ADD HL,DE / JR NC (30 T-states a strike: the carry out of 0xFFFF ends
;    it); ordinary, flags 0x6001-0x7FFF, LD (HL),A / ADC HL,DE / JP P (32: the sign bit set at 0x8000 ends it).
;  - prime = 2q + 0x3FFF where q is the address after the flag found (both layouts: 2 x FLAGS = 0xC002 mod 64K).
    DEVICE ZXSPECTRUM48
    IF ORDINARY
RACE_ORG    EQU 0x5E00
FLAGS       EQU 0x6001
    ELSE
RACE_ORG    EQU 0x8000
FLAGS       EQU 0xE001
    DEFINE RUNNER_LOW              ; race.asm at 0xC000: the flags fill 0xE001 to the top
    ENDIF
SELF_OK     EQU 0
FILL_TOP    EQU (FLAGS+SIZE+1) & 0xFFFF
    ORG RACE_ORG
race_title:
    call pstr
    db "BYTE's sieve, 8191 flags,",13,"way (c): PUSH, CPIR, no compare",13,0
    ret

job:
job_begin:
    di
    ld (saved_sp),sp
    ld a,10
    ld (iter),a
.iter:
    ld sp,FILL_TOP                  ; 8,192 bytes down from the end: the 8,191 flags and the byte below them
    ld hl,0x0101
    ld b,64
.fill:
    DUP 64
    push hl
    EDUP
    djnz .fill
    ld sp,(saved_sp)
    ld ix,0                         ; the count
    ld hl,FLAGS
    ld bc,SIZE+1
    ld a,1
.scan:
    cpir
    jr nz,.done                     ; no flag left
    inc ix
    push hl
    add hl,hl
    ld de,0x3FFF
    add hl,de
    ex de,hl                        ; DE = prime
    pop hl
    push hl
    dec hl
    IF ORDINARY
    or a
    adc hl,de                       ; k
    jp m,.none
    xor a
.strike:
    ld (hl),a
    adc hl,de
    jp p,.strike
    ELSE
    add hl,de                       ; k
    jr c,.none
    xor a
.strike:
    ld (hl),a
    add hl,de
    jr nc,.strike
    ENDIF
.none:
    pop hl
    ld a,b
    or c
    ld a,1
    jr nz,.scan
.done:
    ld (count),ix
    ld a,(iter)
    dec a
    ld (iter),a
    jp nz,.iter
    ld sp,(saved_sp)
job_end:
    ret
saved_sp:
    dw 0

    INCLUDE "sievedefs.asm"
    ASSERT $ < FLAGS-1
race_end:
    INCLUDE "race.asm"
    SAVEBIN "race.bin",RACE_ORG,race_end-RACE_ORG
    SAVEBIN "runner.bin",runner_start,runner_end-runner_start
