; Race 2, way (c): quarter squares. a x b = sq(a + b) - sq(|a - b|), sq(n) = n x n / 4 rounded down (exact, because
; a + b and a - b are both even or both odd). One table of sq(n) for n 0 to 511: its low bytes in two pages, its
; high bytes in the next two (1,024 bytes, page-aligned), so H picks the page and INC H INC H moves from a low byte
; to its high byte. We found no period source for a table multiply on the Z80; the 6502 side uses the same method.
    DEVICE ZXSPECTRUM48
    INCLUDE "muldefs.asm"
SELF_OK     EQU 1
race_title:
    call pstr
    db "Multiply all 65536 pairs,",13,"way (c): quarter squares",13,0
    ret
race_init:
    ret

    MULJOB 1

mul:                                ; A x E -> HL
    ld c,a                          ; a
    add a,e                         ; a + b: low 8 bits, the ninth in the carry
    ld l,a
    ld a,0
    adc a,QSQ >> 8                  ; the page: first or second of the low bytes
    ld h,a
    ld a,(hl)                       ; sq(a + b), low byte
    inc h
    inc h
    ld h,(hl)                       ; high byte
    ld l,a
    ld a,c
    sub e                           ; a - b
    jr nc,.p
    neg                             ; |a - b|
.p:
    ld c,a
    ld b,QSQ >> 8
    ld a,(bc)                       ; sq(|a - b|), low byte
    ld e,a
    inc b
    inc b
    ld a,(bc)                       ; high byte
    ld d,a
    and a                           ; carry off
    sbc hl,de
    ret

    ASSERT $ <= QSQ
    ORG QSQ
    INCLUDE "qsquares.inc"
    INCLUDE "muldefs_tail.asm"
