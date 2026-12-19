; spritedefs.asm: race 3 (a 16 x 16 masked sprite drawn into the display file) for the Spectrum, everything but the
; job. The display file at 0x4000 is laid out in thirds: pixel (x, y) is in the byte at
;   0x4000 + (y AND 0xC0) x 32 + (y AND 7) x 256 + (y AND 0x38) x 4 + x / 8, bit 7 - (x AND 7)
; Before each counted draw the picture is filled with the background (pixel rows of 0xAA on even y, 0x55 on odd;
; in this layout, 0xAA where the address's high byte is even); VAR 0 draws at x 96, VAR 1 at x 99 (x AND 7 = 3), y 84
; both (rows 84 to 99: three character rows). The check is the CRC-32 of the whole display file after the draw.
    IF ORDINARY
RACE_ORG    EQU 0x5E00
DATA        EQU 0x7000
    ELSE
RACE_ORG    EQU 0x8000
DATA        EQU 0x9000
    ENDIF
PRESHIFT    EQU DATA                ; 8 blocks of 128 bytes (way c)
YTAB        EQU DATA + 0x400        ; low bytes of row addresses, then high bytes (way c)
SPRITE      EQU DATA + 0x600        ; sprite.bin: 32 bytes of picture, 32 of mask
    ORG RACE_ORG

race_init:
    ld hl,0x5800
    ld de,0x5801
    ld bc,767
    ld (hl),0x38                    ; black ink on white paper
    ldir
    IF VAR
    ld a,SPRITE_X_SHIFTED
    ELSE
    ld a,SPRITE_X_ALIGNED
    ENDIF
    ld (sx),a
    ld a,SPRITE_Y
    ld (sy),a
race_pre:
    ld hl,0x4000
.l:
    ld a,h
    and 1
    ld a,0xAA
    jr z,.e
    ld a,0x55
.e:
    ld (hl),a
    inc hl
    ld a,h
    cp 0x58
    jr nz,.l
    ret

race_check:
    call crc_start
    ld ix,0x4000
    ld bc,6144
    call crc_block
    call crc_end
    ld hl,crc32
    ld de,res_chk
    ld bc,4
    ldir
    IF VAR
    ld hl,EXP_SCR_SHIFTED
    ELSE
    ld hl,EXP_SCR_ALIGNED
    ENDIF
    call crc_is
    ld a,1
    jr z,.ok
    xor a
.ok:
    ld (res_ok),a
    ret

race_report:
    call pstr
    db "at x ",0
    ld a,(sx)
    ld l,a
    ld h,0
    call pnum16
    call pstr
    db ", y ",0
    ld a,(sy)
    ld l,a
    ld h,0
    call pnum16
    call pstr
    db 13,"Screen CRC-32 ",0
    call crc_print
    ld a,13
    jp putc

sx:         db 0
sy:         db 0
    INCLUDE "expect.inc"
