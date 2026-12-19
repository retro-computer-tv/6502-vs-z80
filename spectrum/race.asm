; race.asm: what surrounds every race on the Spectrum. It puts the race's name on the screen, waits, says GO, runs the
; job REPS times with interrupts off and beeps. The Spectrum's own clock counts interrupts, so it can't time a job run
; without them: it prints that it has finished and what it worked out, never a time. Then it holds the result on the
; screen and checks the job's output (race_tail.asm's CRC-32).
;
; build.py passes REPS, ORDINARY (1: the program in the 16K shared with the screen), HOLD (seconds the result stays
; up) and START_T, the delay in T-states after an interrupt that sets where in the frame the job starts: in shared
; memory that decides how often the ULA holds the processor up. words.asm gives each program its words.
; SCREENCOPY: the copy to the screen, five times, from five places in the frame (FIVE_1 to FIVE_5).
; SPRITE_GRID: the sprite race, 100 places, REPS draws at each. EMPTY: the job left out, to count the loop round it.

FRAMES      EQU 23672
ROM_CLS     EQU 0x0DAF
CHAN_OPEN   EQU 0x1601

    IFDEF RUNNER_LOW
RUNNER_ORG EQU 0xC000                       ; a race whose data fills the top of memory (sieve_c, clean)
    ELSE
RUNNER_ORG EQU 0xF000
    ENDIF
CRC_T0      EQU RUNNER_ORG + 0x0A00
RES         EQU RUNNER_ORG + 0x0E00

    MACRO WAITT n                            ; exactly n T-states (n 60 or more), in uncontended memory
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

    MACRO FROMINT n                          ; interrupts off, n T-states after the next one's routine has returned
    ld iy,0x5C3A
    im 1
    ei
    halt
    di
    WAITT n
    ENDM

    ORG RUNNER_ORG
runner_start:
entry:
    di
    ld (basic_sp),sp
    IF ORDINARY != 1
    ld sp,RUNNER_ORG                       ; the stack in uncontended RAM, just below this code
    ENDIF
    xor a
    ld (res_ok),a
    ld (phase),a
    call crc_init
    call ROM_CLS
    IFDEF SCREENCOPY
    call five
    jp hold
    ENDIF
    IFNDEF SPRITE_GRID
    call race_init
    ENDIF
    ld a,2
    call CHAN_OPEN
    call show_title
    ld b,190                                ; the title for 190 frames
    call frames_b
    IFDEF SPRITE_GRID
    call race_init                          ; the bitmap with its background, white on black
    ld hl,0x5800
    ld de,0x5801
    ld bc,767
    ld (hl),0x47
    ldir
    ld a,0x47
    ld (23693),a                            ; ATTR P, for what is printed over it
    ld (23695),a
    xor a
    out (254),a
    ld b,50
    call frames_b
    ELSE
    call race_pre
    call show_go
    ENDIF
    FROMINT START_T
go_mark:
    IFDEF SPRITE_GRID
    call sprite_run
    ELSEIF REPS == 1
    call job
    ELSE
    ld bc,REPS
.run:
    push bc
    IFDEF EMPTY
    call empty_job
    ELSE
    call job
    ENDIF
    pop bc
    dec bc
    ld a,b
    or c
    jr nz,.run
    ENDIF
stop_mark:
    ld iy,0x5C3A
    ld a,2
    call CHAN_OPEN
    call show_done                          ; FINISHED (a few thousandths of a second), then the beep
    ld bc,600
    IFDEF SPRITE_GRID
    ld e,0
    ELSE
    ld e,7
    ENDIF
    call beep
    call show_result
hold:
    ld c,HOLD                               ; seconds, about
.h:
    push bc
    ld b,50
    call frames_b
    pop bc
    dec c
    jr nz,.h
    IFNDEF SCREENCOPY
    IFDEF SPRITE_GRID
    call sprite_check
    ELSE
    call race_check
    ENDIF
    ENDIF
done:
    jr done

empty_job:
    ret

frames_b:                                   ; B frames
    ld iy,0x5C3A
    im 1
    ei
.f:
    halt
    djnz .f
    di
    ret

beep:                                       ; BC half waves of 1,000 Hz on the beeper, the border E
    ld a,e
    xor 0x10
    ld e,a
    out (254),a
    ld d,130
.d:
    dec d
    jr nz,.d
    dec bc
    ld a,b
    or c
    jr nz,beep
    ld a,e
    and 7
    out (254),a
    ret

    IFDEF SPRITE_GRID
; 100 places, 10 across (24 pixels apart) and 10 down (16 apart), REPS draws at each: the same places as on the other
; two machines, from x 8 (the Spectrum's screen is 256 wide, theirs 320)
sprite_run:
    ld a,4
    ld (sy),a
    ld a,10
    ld (s_row),a
.row:
    ld a,8
    ld (sx),a
    ld a,10
    ld (s_col),a
.cell:
    ld a,REPS
    ld (s_rep),a
.draw:
    IFDEF EMPTY
    call empty_job
    ELSE
    call job
    ENDIF
    ld hl,s_rep
    dec (hl)
    jr nz,.draw
    ld a,(sx)
    add a,24
    ld (sx),a
    ld hl,s_col
    dec (hl)
    jr nz,.cell
    ld a,(sy)
    add a,16
    ld (sy),a
    ld hl,s_row
    dec (hl)
    jr nz,.row
    ret
sprite_check:                               ; the 100 sprites are there to see
    ld a,1
    ld (res_ok),a
    ret
s_row:      db 0
s_col:      db 0
s_rep:      db 0
    ENDIF

    IFDEF SCREENCOPY
; the copy to the screen, five times, each from its own place in the frame; a blank screen before each
five:
    ld hl,0x5800                            ; bright white on blue, the border blue
    ld de,0x5801
    ld bc,767
    ld (hl),0x4F
    ldir
    ld a,1
    out (254),a
    ld a,0x4F
    ld (23624),a
    MACRO ONE t
    call blank
    ld b,50
    call frames_b
    FROMINT t
    call job
    ld bc,160
    ld e,1
    call beep
    ld b,75
    call frames_b
    ENDM
    ld b,50
    call frames_b
    ONE FIVE_1
    ONE FIVE_2
    ONE FIVE_3
    ONE FIVE_4
    ONE FIVE_5
    call race_check
    ret
blank:
    ld hl,0x4000
    ld de,0x4001
    ld bc,6143
    ld (hl),0
    ldir
    ret
    ENDIF

    INCLUDE "words.asm"
    INCLUDE "race_tail.asm"
