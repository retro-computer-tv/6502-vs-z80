; Race 2, the quicker program: the same quarter squares and the same 1,024-byte table as mul_c.asm, with fewer
; instructions (the sum's page in B and the difference's in H, so each byte of the answer is one LD A,(BC) and one SUB
; or SBC A,(HL)) and the loop's two numbers kept in registers (D = a, E = b), the answer left in memory, as the quicker
; 6502 program (6502/mul_c.asm) keeps b in Y and leaves its answer in memory. We found no period source for either.
    DEVICE ZXSPECTRUM48
    INCLUDE "muldefs.asm"
SELF_OK     EQU 1
race_title:
    call pstr
    db "Multiply all 65536 pairs,",13,"way (e): quarter squares",13,0
    ret
race_init:
    ret

job:
job_begin:
    ld de,0                         ; a = D, b = E
.loop:
    call mulk
    inc e
    jr nz,.loop
    inc d
    jr nz,.loop
job_end:
    ret

mulk:                               ; D x E -> (prod); D and E are kept
    ld a,d
    add a,e
    ld c,a
    ld b,QSQ >> 8
    jr nc,.s
    inc b
.s:
    ld a,d
    sub e
    jr nc,.p
    neg
.p:
    ld l,a
    ld h,QSQ >> 8
    ld a,(bc)
    sub (hl)
    ld (prod),a
    inc b
    inc b
    inc h
    inc h
    ld a,(bc)
    sbc a,(hl)
    ld (prod+1),a
    ret

mul:                                ; for the check: A x E -> HL
    ld d,a
    call mulk
    ld hl,(prod)
    ret

    ASSERT $ <= QSQ
    ORG QSQ
    INCLUDE "qsquares.inc"
    INCLUDE "muldefs_tail.asm"
