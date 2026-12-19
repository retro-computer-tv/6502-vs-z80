; sievedefs.asm: race 4 (BYTE's sieve: Gilbreath, September 1981; 8,191 flags, ten iterations, 1,899 primes) for
; the Spectrum: everything but the job. A flag is 1 while set and 0 once crossed out. The check: the count of the
; last iteration is 1,899 and the CRC-32 of the 8,191 flags is 4c7ed55c (expect.inc).
SIZE        EQU 8190

race_init:
race_pre:
    ret

race_check:
    call crc_start
    ld ix,FLAGS
    ld bc,SIZE+1
    call crc_block
    call crc_end
    ld hl,(count)
    ld (res_chk),hl
    ld hl,crc32
    ld de,res_chk+2
    ld bc,4
    ldir
    xor a
    ld (res_ok),a
    ld hl,(count)
    ld de,EXP_SIEVE_COUNT
    or a
    sbc hl,de
    ret nz
    ld hl,EXP_SIEVE_CRC
    call crc_is
    ret nz
    ld a,1
    ld (res_ok),a
    ret

race_report:
    call pstr
    db "Primes ",0
    ld hl,(count)
    call pnum16
    call pstr
    db " (10 iterations)",13,"Flags CRC-32 ",0
    call crc_print
    ld a,13
    jp putc

count:      dw 0
iter:       db 0
    INCLUDE "expect.inc"
