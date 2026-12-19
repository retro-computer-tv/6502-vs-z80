; race.inc: what surrounds every race on the Commodore 64 and the BBC Micro. It puts the race's name on the screen,
; waits, says GO, runs the job, beeps the moment the timer stops and prints the timer's count at once. Then it holds
; the result on the screen and checks the job's output (race_check), leaving the verdict in STATUS: 1 right, $FF wrong.
;
; words.inc gives each program its words and settings. PLAIN 1: lines printed one under another and back to BASIC's
; prompt (the long loop, the interrupts). SPRITE_GRID 1: the sprite race, 100 places on the screen, the sprite drawn
; CFG_LOOP times at each before the next.
;
; The count is the timer's reading less the same reading around an empty job. CFG_LOOP 1: exactly the sequence
; timer_start, JSR job, timer_stop. More than 1: the jobs run one after another and the whole span is timed, less
; the same loop calling the empty job, divided by the number of jobs.

start:  jmp main                ; SYS 4096, CALL &1000
CFG_SCREEN  dc.b 0              ; C64: 0 the screen blanked while the job runs, 1 on
CFG_REPS    dc.b 1              ; (the races' sources name it)
CFG_VAR     dc.b VAR
CFG_LOOP    dc.b <RUNS,>RUNS            ; how many times the job runs
CFG_LEAD    dc.b LEAD            ; frames the title stays up before GO (0: on at once)
CFG_HOLD    dc.b 60             ; tens of frames the result stays up before the check
CFG_D1      dc.b 1              ; the start's place in the frame (C64, screen on): a delay in steps of 5 cycles (D1),
CFG_D2      dc.b 1              ; of about 1,284 (D2), and the last 2 to 7 (D3, 5 to 0)
CFG_D3      dc.b 5
        org $1010
start_on:
        jmp main_on             ; SYS 4112: the C64 with its screen on

        include "machine.inc"
        include "words.inc"

        subroutine
main_on:
        lda #1
        sta CFG_SCREEN
main:
        jsr machine_init
        lda #0
        sta STATUS
        sta REPSDONE
        IF PLAIN == 0
        jsr clear
        ENDIF
        IF SPRITE_GRID == 0
        jsr race_init
        ENDIF
        jsr show_title
        lda CFG_LEAD
        beq .go
        jsr frames
.go
        IF SPRITE_GRID
        jsr race_init           ; the bitmap, its background
        jsr race_pre
        lda #50
        jsr frames
        ELSE
        jsr race_pre
        jsr show_go
        ENDIF
        sei
        jsr screen_for_run
        jsr empty               ; the empty span, into CAL
        jsr align
        IF SPRITE_GRID == 0
        lda CFG_LOOP
        cmp #1
        bne .many
        jsr timer_start
        jsr job
        jsr timer_stop
        jmp stopped
        ENDIF
.many   lda #<job
        ldx #>job
        jsr aim
        jsr timer_start
go_mark:
        jsr run_loop
stop_mark:
        jsr timer_stop
stopped:
        jsr beep_on
        jsr screen_after_run
        jsr timers_release
        cli
        IF MACHINE == 2
        lda #7                  ; the BBC's own beep, its sound queue running again
        jsr OSWRCH
        ENDIF
        jsr count_num
        jsr show_result
shown:
        lda #14
        jsr frames
        jsr beep_off
        IF PLAIN == 0
        ldy CFG_HOLD
.h      tya
        pha
        lda #10
        jsr frames
        pla
        tay
        dey
        bne .h
        ENDIF
        IF SPRITE_GRID
        jsr sprite_last
        ENDIF
        jsr race_check
checked:
        nop
        IF PLAIN
        jsr machine_exit
finish: rts
        ELSE
finish: jmp finish
        ENDIF

; A frames, one after another
        subroutine
frames: sta FN
.f      jsr wait_frame
        dec FN
        bne .f
        rts

; the job called by run_loop: A, X its address
        subroutine
aim:    sta run_jsr+1
        stx run_jsr+2
        rts

cal_job:
        nop
        nop
        rts

; the empty span: CFG_LOOP 1, the least of 8 (a C64 bad line can fall in one); more, the loop once
        subroutine
empty:
        IF SPRITE_GRID == 0
        lda CFG_LOOP
        cmp #1
        beq .one
        ENDIF
        lda #<cal_job
        ldx #>cal_job
        jsr aim
        jsr timer_start
        jsr run_loop
        jsr timer_stop
        ldx #3
.c      lda TRAW,x
        sta CAL,x
        dex
        bpl .c
        rts
.one    lda #8
        sta CALN
        lda #$FF
        ldx #3
.m      sta CAL,x
        dex
        bpl .m
.try    jsr timer_start
        jsr cal_job
        jsr timer_stop
        sec
        lda TRAW
        sbc CAL
        lda TRAW+1
        sbc CAL+1
        bcs .next
        ldx #3
.s      lda TRAW,x
        sta CAL,x
        dex
        bpl .s
.next   ldy CALN                ; a few cycles more each time: another place in the frame
.w      dey
        bne .w
        dec CALN
        bne .try
        rts

; the start moved later in the frame by CFG_D1 to D3 (C64, screen on: where the job starts decides its bad lines)
        subroutine
align:  ldy CFG_D1
        ldx CFG_D2
.d      dey
        bne .d
        dex
        bne .d
        lda CFG_D3
        sta .b+1
        clv
.b      bvc .sled
.sled   dc.b $C9,$C9,$C9,$C9,$C5,$EA    ; entered at byte n: 7, 6, 5, 4, 3 or 2 cycles
        rts

; beep: the C64's SID, voice 1, a square wave at 1,000 Hz (the BBC's is its own VDU 7)
        subroutine
beep_on:
        IF MACHINE == 1
        ldx #6
.s      lda sidv,x
        sta $D400,x
        dex
        bpl .s
        lda #15
        sta $D418
        lda #$41
        sta $D404
        ENDIF
        rts
        IF MACHINE == 1
sidv    dc.b $85,$42,$00,$08,$40,$00,$F0
        ENDIF
beep_off:
        IF MACHINE == 1
        lda #$40
        sta $D404
        ENDIF
        rts

        IF SPRITE_GRID
; 100 places, 10 across (24 pixels apart) and 10 down (16 apart); CFG_LOOP draws at each. Every place has x a
; multiple of 8 and y 4 more than a multiple of 8, as the single draw's (96, 84): the same path through the job.
GX      = 32
GY      = 4
        subroutine
run_loop:
        lda #0
        sta sx+1
        lda #GY
        sta sy
        lda #10
        sta FROW
.row    lda #GX
        sta sx
        lda #10
        sta FCOL
.cell   lda CFG_LOOP
        sta FREP
run_jsr:
        jsr job
        dec FREP
        bne run_jsr
        lda sx
        clc
        adc #24
        sta sx
        dec FCOL
        bne .cell
        lda sy
        clc
        adc #16
        sta sy
        dec FROW
        bne .row
        rts
sprite_last:
        lda #GX+9*24
        sta sx
        lda #GY+9*16
        sta sy
        rts
        ELSE
        subroutine
run_loop:
        lda CFG_LOOP
        sta FREP
        lda CFG_LOOP+1
        sta FREP+1
run_jsr:
        jsr job
        lda FREP
        bne .lo
        dec FREP+1
.lo     dec FREP
        lda FREP
        ora FREP+1
        bne run_jsr
        rts
        ENDIF

        include "print.inc"

FN      ds.b 1
FREP    ds.b 2
FROW    ds.b 1
FCOL    ds.b 1
DV      ds.b 3                  ; a 24-bit divisor, and the remainder
RM      ds.b 3
FTMP    ds.b 4
FHUN    ds.b 1
FDIG    ds.b 1
runner_end:

        org RACE_ORG
