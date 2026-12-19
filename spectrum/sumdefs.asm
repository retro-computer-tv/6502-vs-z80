; sumdefs.asm: race 6 (add 1,024 sixteen-bit numbers into a 24-bit total) for the Spectrum. The numbers are
; sum.bin (little-endian), page-aligned; the job leaves the total in `total` (three bytes, low first). The
; check compares it with expect.inc (8,644,966 = 0x83E966).
    IF ORDINARY
RACE_ORG    EQU 0x5E00
NUMS        EQU 0x7000
    ELSE
RACE_ORG    EQU 0x8000
NUMS        EQU 0xA000
    ENDIF
COUNT       EQU 1024
    ORG RACE_ORG

race_init:
race_pre:
    ld hl,0
    ld (total),hl
    ld (total+1),hl
    ret

race_check:
    ld hl,total
    ld de,res_chk
    ld bc,3
    ldir
    ld hl,total
    ld de,EXP_SUM_TOTAL
    ld b,3
    ld a,1
    ld (res_ok),a
.l:
    ld a,(de)
    cp (hl)
    jr nz,.no
    inc hl
    inc de
    djnz .l
    ret
.no:
    xor a
    ld (res_ok),a
    ret

race_report:
    call pstr
    db "Total ",0
    ld hl,(total)
    ld (num32),hl
    ld a,(total+2)
    ld l,a
    ld h,0
    ld (num32+2),hl
    call pnum32
    ld a,13
    jp putc

total:      ds 3
    INCLUDE "expect.inc"
