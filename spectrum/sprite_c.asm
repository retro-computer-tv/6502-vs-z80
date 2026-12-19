; Race 3, way (c), the fastest period way: pre-shifted copies (Raffaele Cecco on Cybernoid, Sinclair User 75, June
; 1988: "All the sprite data was stored pre-shifted to the required pixel positions for maximum speed"; Sinclair
; User 73, April 1988: graphics "pre-rotated into all the necessary positions"), a table of the display file's row
; addresses (Pete Cooke, "The Value of Tables", ZX Computing, March 1987), and the data read with POP, interrupts
; off (Sinclair User 73). The 8 shifted copies are 128-byte blocks (mask, picture pairs: POP DE gives E the mask,
; D the picture): 672 bytes of data at x AND 7 = 1 to 7 (3 bytes a row) and 64 at 0 (2 bytes a row); the table is
; 384 bytes (low bytes in one page, high in the next). Per row: the address from the table plus the column (41
; T-states), then per byte POP DE / LD A,(HL) / AND E / OR D / LD (HL),A / INC L. The 16 rows unrolled; x AND 7 = 0
; has its own two-column copy.
    DEVICE ZXSPECTRUM48
    INCLUDE "spritedefs.asm"
SELF_OK     EQU 0
race_title:
    call pstr
    db "Sprite 16x16 with mask, way (c)",13,"pre-shifted, row table, POP",13,0
    ret

    MACRO ROWADDR
    ld l,b
    ld h,YTAB >> 8
    ld a,(hl)
    inc h
    ld h,(hl)
    or c
    ld l,a
    inc b
    ENDM
    MACRO PUTBYTE
    pop de
    ld a,(hl)
    and e
    or d
    ld (hl),a
    ENDM

job:
job_begin:
    di
    ld (saved_sp),sp
    ld a,(sx)
    ld c,a
    and 7
    jp z,.aligned
    rrca                            ; block = PRESHIFT + shift x 128
    ld e,a
    and 0x80
    ld l,a
    ld a,e
    and 3
    add a,PRESHIFT >> 8
    ld h,a
    ld sp,hl
    ld a,c
    rrca
    rrca
    rrca
    and 0x1F
    ld c,a                          ; column
    ld a,(sy)
    ld b,a                          ; y
    DUP 16
    ROWADDR
    PUTBYTE
    inc l
    PUTBYTE
    inc l
    PUTBYTE
    EDUP
    jp .exit
.aligned:
    ld hl,PRESHIFT
    ld sp,hl
    ld a,c
    rrca
    rrca
    rrca
    and 0x1F
    ld c,a
    ld a,(sy)
    ld b,a
    DUP 16
    ROWADDR
    PUTBYTE
    inc l
    PUTBYTE
    EDUP
.exit:
    ld sp,(saved_sp)
job_end:
    ret
saved_sp:
    dw 0
    INCLUDE "spritetail.asm"
