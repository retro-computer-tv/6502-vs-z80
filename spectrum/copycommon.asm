; copycommon.asm: race 1's untimed parts. Before each counted run the destination is cleared, so a copy that
; fails can't pass on what the last one left; the check is the CRC-32 of the destination, which must be the input
; file's (copy.bin: a39047a8).
race_init:
    ret

race_pre:
    ld hl,DST
    ld de,DST+1
    ld bc,LEN-1
    ld (hl),0
    ldir
    ret

race_check:
    call crc_start
    ld ix,DST
    ld bc,LEN
    call crc_block
    call crc_end
    ld hl,crc32
    ld de,res_chk
    ld bc,4
    ldir
    ld hl,EXP_COPY_CRC
    call crc_is
    ld a,1
    jr z,.ok
    xor a
.ok:
    ld (res_ok),a
    ret

race_report:
    call pstr
    db "Copy CRC-32 ",0
    call crc_print
    ld a,13
    jp putc

    INCLUDE "expect.inc"
