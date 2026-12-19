; stripe.asm: Steve Turner's border timing (ZX Computing, November 1986) round the stack sum (sum_c.asm), with all of
; the sum, its numbers and its stack in the 16K shared with the screen; everything here is above 0x8000, where the ULA
; never stops the processor.
;
; The border is black, yellow while the sum runs, once every picture. Interrupts are off from the first sum to the last
; (the sum itself turns them off and, set off late in one picture, it is still running when the next begins), so the
; picture's 69,888 ticks are kept by counting them: after each sum the loop waits the rest of the picture out, to the
; tick. That rest depends on how long the sum took, so each picture has an entry in `pads` (stripe_pads.asm): a count
; for the 26-tick loop and the address of one of 26 tails, 20 to 45 ticks long. A longer wait by 224 sets the next sum
; off one line of the television later. The first sum starts at the same place for 60 seconds, then one line later
; every five pictures, 120 times, so the yellow band grows as the sum meets more of the screen's drawing.

ROM_CLS     EQU 0x0DAF
CHAN_OPEN   EQU 0x1601
RUNNER_ORG EQU 0x9000
CRC_T0      EQU 0x8000                       ; race_tail.asm's CRC table: not used here
RES         EQU 0xFE00
YELLOW      EQU 6
PAPER       EQU 0x4F                         ; bright white on blue

    MACRO WAITT n                            ; exactly n T-states (n 60 or more): race.asm's
WK = (n - 15) / 26
    ld hl,WK
.w:
    dec hl
    ld a,h
    or l
    jr nz,.w
WR = n - (10 + 26 * WK - 5)
    WHILE WR >= 14
    nop
WR = WR - 4
    ENDW
    IF WR == 10
    nop
    inc hl
    ELSEIF WR == 11
    nop
    ld a,0
    ELSEIF WR == 12
    nop
    nop
    nop
    ELSEIF WR == 13
    inc hl
    ld a,0
    ELSE
    ASSERT 0
    ENDIF
    ENDM

    ORG RUNNER_ORG
runner_start:
entry:
    di
    ld (basic_sp),sp
    xor a
    ld (res_ok),a
    ld (phase),a
    call race_init
    ld a,PAPER
    ld (23693),a                             ; ATTR P
    ld (23695),a                             ; ATTR T
    ld (23624),a                             ; BORDCR, the lower screen's
    call ROM_CLS
    xor a
    out (254),a
    ld a,2
    call CHAN_OPEN
    call show_title
    ld b,25
    ld iy,0x5C3A
    im 1
    ei
.f:
    halt
    djnz .f
    di
    WAITT START_T
stripe:
    ld a,YELLOW
    out (254),a
    call job
    xor a
    out (254),a
off_mark:
    ld hl,(pad_at)
    ld e,(hl)
    inc hl
    ld d,(hl)
    inc hl
    ld c,(hl)
    inc hl
    ld b,(hl)
    inc hl
    ld (pad_at),hl
.w:
    dec de                                   ; 26 ticks a turn, 21 the last
    ld a,d
    or e
    jr nz,.w
    ld h,b
    ld l,c
    jp (hl)
next:
    ld hl,(left)
    dec hl
    ld (left),hl
    ld a,h
    or l
    jp nz,stripe
    call race_check                         ; the last sum's total
    ld a,4
    ld (phase),a
done:
    jr done

pad_at:     dw pads
left:       dw PICTURES
            db TAPE_T                        ; not used by the program
    INCLUDE "stripe_pads.asm"                ; the 26 tails and the table
    INCLUDE "words.asm"
    INCLUDE "race_tail.asm"
