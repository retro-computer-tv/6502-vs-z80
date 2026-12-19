; muldefs.asm: race 2 (multiply 8 x 8 bits to 16, every one of the 65,536 pairs) for the Spectrum: the memory map,
; the job's driver and the check. The job runs a (outer) and b (inner) from 0 to 255 through the word `mpair`
; (low byte b, high byte a), calling the routine for each mpair: call_at is the CALL, call_ret the instruction after
; it, so the per-call figure is the call, the routine and its RET. Ways (b) and (c) take a in A and b in E (loaded
; by the driver before call_at) and leave the product in HL; way (a) is Zaks's routine, which loads its operands
; from memory and stores its result itself. The check, after the counted runs, calls the same routine for every mpair
; again and keeps a 32-bit sum, a 16-bit XOR and the CRC-32 of the products as little-endian words, all three
; compared with expect.inc.
    IF ORDINARY
RACE_ORG    EQU 0x5E00
QSQ         EQU 0x6000              ; the quarter-square tables (way c), 1,024 bytes, page-aligned
    ELSE
RACE_ORG    EQU 0x8000
QSQ         EQU 0x9000
    ENDIF
    ORG RACE_ORG

    MACRO MULJOB loadregs
job:
job_begin:
    ld hl,0
    ld (mpair),hl
.loop:
    IF loadregs
    ld a,h                          ; a
    ld e,l                          ; b
    ENDIF
call_at:
    call mul
call_ret:
    ld hl,(mpair)
    inc hl
    ld (mpair),hl
    ld a,h
    or l
    jr nz,.loop
job_end:
    ret
    ENDM

race_pre:
    ret

race_check:
    ld hl,0
    ld (sum32),hl
    ld (sum32+2),hl
    ld (xor16),hl
    ld (mpair),hl
    call crc_start
.l:
    ld hl,(mpair)
    ld a,h
    ld e,l
    call mul
    ld (prod),hl
    ld de,(sum32)                   ; sum32 += product
    add hl,de
    ld (sum32),hl
    ld hl,(sum32+2)
    ld de,0
    adc hl,de
    ld (sum32+2),hl
    ld hl,(xor16)                   ; xor16 ^= product
    ld a,(prod)
    xor l
    ld l,a
    ld a,(prod+1)
    xor h
    ld h,a
    ld (xor16),hl
    ld ix,prod                      ; CRC-32 of the product, low byte first
    ld bc,2
    call crc_block
    ld hl,(mpair)
    inc hl
    ld (mpair),hl
    ld a,h
    or l
    jr nz,.l
    call crc_end
    ld hl,sum32
    ld de,res_chk
    ld bc,10
    ldir                            ; sum32, xor16, crc32 into the result block
    ld a,1
    ld (res_ok),a
    ld hl,sum32
    ld de,EXP_MUL_SUM
    ld b,4
    call .cmp
    ld hl,xor16
    ld de,EXP_MUL_XOR
    ld b,2
    call .cmp
    ld hl,EXP_MUL_CRC
    call crc_is
    ret z
    xor a
    ld (res_ok),a
    ret
.cmp:
    ld a,(de)
    cp (hl)
    jr nz,.no
    inc hl
    inc de
    djnz .cmp
    ret
.no:
    xor a
    ld (res_ok),a
    ret

race_report:
    call pstr
    db "Sum of products ",0
    ld hl,(sum32)
    ld (num32),hl
    ld hl,(sum32+2)
    ld (num32+2),hl
    call pnum32
    call pstr
    db 13,"Products CRC-32 ",0
    call crc_print
    ld a,13
    jp putc

mpair:       dw 0
prod:       dw 0
sum32:      dd 0
xor16:      dw 0
    ASSERT xor16 == sum32 + 4
    INCLUDE "expect.inc"
