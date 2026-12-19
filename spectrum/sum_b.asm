; Race 6, way (b), the idiomatic way: DE walks the numbers; each byte is added into HL through A (ADD A,L then
; ADC A,H), and a carry out of the 16 bits adds one to C, the total's third byte. B counts 256 numbers; after each
; 256 the page byte of DE says whether all 1,024 are done. 67 T-states a number (66 when it carries).
    DEVICE ZXSPECTRUM48
    INCLUDE "sumdefs.asm"
SELF_OK     EQU 1
race_title:
    call pstr
    db "Add 1024 16-bit numbers,",13,"way (b): byte adds through A",13,0
    ret

job:
job_begin:
    ld de,NUMS
    ld hl,0
    ld c,l
    ld b,l
.l:
    ld a,(de)
    inc de
    add a,l
    ld l,a
    ld a,(de)
    inc de
    adc a,h
    ld h,a
    jr nc,.nc
    inc c
.nc:
    djnz .l
    ld a,d
    cp (NUMS+2*COUNT) >> 8
    jr nz,.l
    ld (total),hl
    ld a,c
    ld (total+2),a
job_end:
    ret

    INCLUDE "sumtail.asm"
