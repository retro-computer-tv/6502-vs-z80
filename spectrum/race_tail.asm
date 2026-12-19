; Printing (ROM channel 2). putc keeps every register but AF.
putc:
    push bc
    push de
    push hl
    push ix
    rst 16
    pop ix
    pop hl
    pop de
    pop bc
    ret

pstr:                                       ; the zero-ended text after the CALL
    pop hl
.l:
    ld a,(hl)
    inc hl
    or a
    jr z,.e
    call putc
    jr .l
.e:
    jp (hl)

pnum16:                                     ; HL in decimal
    ld (num32),hl
    ld hl,0
    ld (num32+2),hl
pnum32:                                     ; the 32-bit number at num32 in decimal
    ld ix,pow10
    ld b,10
    ld c,0
.dig:
    ld e,0
.sub:
    ld hl,num32
    ld a,(hl)
    sub (ix+0)
    ld (tmp32),a
    inc hl
    ld a,(hl)
    sbc a,(ix+1)
    ld (tmp32+1),a
    inc hl
    ld a,(hl)
    sbc a,(ix+2)
    ld (tmp32+2),a
    inc hl
    ld a,(hl)
    sbc a,(ix+3)
    ld (tmp32+3),a
    jr c,.nosub
    ld hl,(tmp32)
    ld (num32),hl
    ld hl,(tmp32+2)
    ld (num32+2),hl
    inc e
    jr .sub
.nosub:
    ld a,e
    or c
    jr nz,.pr
    ld a,b
    cp 1
    jr nz,.skip
.pr:
    ld a,e
    add a,'0'
    call putc
    ld c,1
.skip:
    ld de,4
    add ix,de
    djnz .dig
    ret

pnum32c:                                     ; the 32-bit number at num32 in decimal
    ld ix,pow10
    ld b,10
    ld c,0
.dig:
    ld e,0
.sub:
    ld hl,num32
    ld a,(hl)
    sub (ix+0)
    ld (tmp32),a
    inc hl
    ld a,(hl)
    sbc a,(ix+1)
    ld (tmp32+1),a
    inc hl
    ld a,(hl)
    sbc a,(ix+2)
    ld (tmp32+2),a
    inc hl
    ld a,(hl)
    sbc a,(ix+3)
    ld (tmp32+3),a
    jr c,.nosub
    ld hl,(tmp32)
    ld (num32),hl
    ld hl,(tmp32+2)
    ld (num32+2),hl
    inc e
    jr .sub
.nosub:
    ld a,e
    or c
    jr nz,.pr
    ld a,b
    cp 1
    jr nz,.skip
.pr:
    ld a,c
    or a
    jr z,.nc
    ld a,b
    cp 3
    jr z,.cm
    cp 6
    jr z,.cm
    cp 9
    jr nz,.nc
.cm:
    ld a,','
    call putc
.nc:
    ld a,e
    add a,'0'
    call putc
    ld c,1
.skip:
    ld de,4
    add ix,de
    djnz .dig
    ret

pow10:
    dd 1000000000,100000000,10000000,1000000,100000,10000,1000,100,10,1

phex8:                                      ; A as two hex digits
    push af
    rrca
    rrca
    rrca
    rrca
    call .n
    pop af
.n:
    and 15
    add a,'0'
    cp '9'+1
    jr c,.p
    add a,7
.p:
    jp putc

add32:                                      ; num32 += tmp32
    ld hl,num32
    ld de,tmp32
    ld b,4
    or a
.l:
    ld a,(de)
    adc a,(hl)
    ld (hl),a
    inc hl
    inc de
    djnz .l
    ret

div32:                                      ; num32 /= DE (DE < 32768); remainder in HL
    ld hl,0
    ld b,32
.l:
    push hl
    ld hl,num32
    sla (hl)
    inc hl
    rl (hl)
    inc hl
    rl (hl)
    inc hl
    rl (hl)
    pop hl
    adc hl,hl
    or a
    sbc hl,de
    jr nc,.set
    add hl,de
    jr .next
.set:
    ld a,(num32)
    or 1
    ld (num32),a
.next:
    djnz .l
    ret

; ---------------------------------------------------------------------------------------------------------------
; CRC-32 (the zlib/PKZIP one: reflected polynomial 0xEDB88320, start 0xFFFFFFFF, final XOR 0xFFFFFFFF), for the
; checks only (never timed). crc_init builds the table; crc_start, then crc_block (IX = data, BC = length) as many
; times as needed, then crc_end leaves the CRC at crc32 (low byte first).
crc_init:
    ld c,0
.n:
    ld l,c                                  ; the entry for C, worked in crc32
    ld h,0
    ld (crc32),hl
    ld l,h
    ld (crc32+2),hl
    ld b,8
.b:
    ld hl,crc32+3
    srl (hl)
    dec hl
    rr (hl)
    dec hl
    rr (hl)
    dec hl
    rr (hl)
    jr nc,.nx
    ld hl,crc32
    ld a,(hl)
    xor 0x20
    ld (hl),a
    inc hl
    ld a,(hl)
    xor 0x83
    ld (hl),a
    inc hl
    ld a,(hl)
    xor 0xB8
    ld (hl),a
    inc hl
    ld a,(hl)
    xor 0xED
    ld (hl),a
.nx:
    djnz .b
    ld h,CRC_T0 >> 8
    ld l,c
    ld a,(crc32)
    ld (hl),a
    inc h
    ld a,(crc32+1)
    ld (hl),a
    inc h
    ld a,(crc32+2)
    ld (hl),a
    inc h
    ld a,(crc32+3)
    ld (hl),a
    inc c
    jr nz,.n
    ret

crc_start:
    ld hl,0xFFFF
    ld (crc32),hl
    ld (crc32+2),hl
    ret

crc_block:                                  ; IX = data, BC = length (BC > 0)
    push bc
    exx
    ld de,(crc32)                           ; E = c0, D = c1
    ld bc,(crc32+2)                         ; C = c2, B = c3
    exx
    pop bc
.l:
    ld a,(ix+0)
    inc ix
    exx
    xor e
    ld l,a
    ld h,CRC_T0 >> 8
    ld a,(hl)
    xor d
    ld e,a
    inc h
    ld a,(hl)
    xor c
    ld d,a
    inc h
    ld a,(hl)
    xor b
    ld c,a
    inc h
    ld b,(hl)
    exx
    dec bc
    ld a,b
    or c
    jr nz,.l
    exx
    ld (crc32),de
    ld (crc32+2),bc
    exx
    ret

crc_byte:                                   ; A = one byte
    push bc
    push ix
    ld (crc_one),a
    ld ix,crc_one
    ld bc,1
    call crc_block
    pop ix
    pop bc
    ret

crc_end:
    ld hl,crc32
    ld b,4
.l:
    ld a,(hl)
    cpl
    ld (hl),a
    inc hl
    djnz .l
    ret

crc_is:                                     ; Z set if crc32 equals the 4 bytes at HL
    ld de,crc32
    ld b,4
.l:
    ld a,(de)
    cp (hl)
    ret nz
    inc hl
    inc de
    djnz .l
    ret

crc_print:
    ld a,(crc32+3)
    call phex8
    ld a,(crc32+2)
    call phex8
    ld a,(crc32+1)
    call phex8
    ld a,(crc32)
    jp phex8

basic_sp:   dw 0
crc_one:    db 0
num32:      dd 0
tmp32:      dd 0
crc32:      dd 0
runner_end:

; The result block: res_ok says whether the check passed
    ORG RES
phase:      db 0        ; +0  1, 2, 3, 4 as the program goes
res_ok:     db 0        ; +1  both checks right
res_ok1:    db 0        ; +2  the check after phase 1
res_ok2:    db 0        ; +3  the check after phase 2
res_mem:    db 0        ; +4  ORDINARY
res_self:   db 0        ; +5  SELF_OK
res_reps:   dw 0        ; +6
res_f0:     dw 0        ; +8  FRAMES before phase 2's runs
res_f1:     dw 0        ; +10 FRAMES after
res_frames: dw 0        ; +12
res_chk:    ds 18       ; +14 the race's own check values
