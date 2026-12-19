; machine.inc: what differs between the two 6502 machines. Assembled with dasm 2.20, -DMACHINE=1 (Commodore 64,
; PAL) or -DMACHINE=2 (BBC Micro Model B). Everything else (race.inc, the races) is the same source for both.
;
; Zero page: $70-$8F is the races' workspace on both machines. On the BBC it is the user's area
; (&70-&8F). On the C64 it is BASIC's (CHRGET lives at $73-$8A), so machine_init saves it and machine_exit puts it
; back before the program returns to BASIC; nothing in between uses BASIC.

ZPSAVE_LEN = $20

        IF MACHINE == 1
;---------------------------------------------------------------------------------------------- Commodore 64
CHROUT  = $FFD2                 ; KERNAL: print the character in A (PETSCII)
UNITS   = 1                     ; the self-timer counts processor cycles

        subroutine
putc:   jmp CHROUT

        subroutine
machine_init:
        ldx #ZPSAVE_LEN-1
.save   lda $70,x
        sta zpsave,x
        dex
        bpl .save
        rts

        subroutine
machine_exit:
        ldx #ZPSAVE_LEN-1
.rest   lda zpsave,x
        sta $70,x
        dex
        bpl .rest
        rts

; The timed span, C64: CIA 2's timer A counts every clock cycle (phi 2) and timer B counts timer A's underflows,
; so B:A counts down by one a cycle from $FFFFFFFF. Both stop when A stops. CIA 2's interrupts (the C64's NMI)
; are switched off first.
        subroutine
timer_start:
        lda #$7F
        sta $DD0D               ; CIA 2: no interrupts
        lda #$FF
        sta $DD04
        sta $DD05               ; timer A latch $FFFF
        sta $DD06
        sta $DD07               ; timer B latch $FFFF
        lda #%01010001          ; timer B: force load, count timer A's underflows, start
        sta $DD0F
        lda #%00010001          ; timer A: force load, count cycles, continuous, start
        sta $DD0E               ; counting starts here
        rts

        subroutine
timer_stop:
        lda #%00000000
        sta $DD0E               ; timer A stops (and B with it): counting ends here
        sec
        lda #$FF
        sbc $DD04
        sta TRAW
        lda #$FF
        sbc $DD05
        sta TRAW+1
        lda #$FF
        sbc $DD06
        sta TRAW+2
        lda #$FF
        sbc $DD07
        sta TRAW+3
        rts

timers_release:
        rts

; Clean = the screen blanked (DEN off: no bad lines); ordinary = the screen on. A frame whose line $30 saw DEN on
; keeps its bad lines, so after blanking, wait for two new frames before anything is timed. No sprites either way.
        subroutine
screen_for_run:
        lda CFG_SCREEN
        bne .on
        lda $D011
        and #%11101111
        sta $D011
        jsr wait_frame
        jsr wait_frame
.on     rts

        subroutine
screen_after_run:
        lda $D011
        ora #%00010000
        sta $D011
        rts

; wait for raster line 0 (the start of a new frame), with interrupts off or on
        subroutine
wait_frame:
.a      lda $D012               ; first leave line 0, if we are on it
        bne .b
        lda $D011
        bpl .a
.b      lda $D012               ; then wait for line 0: low byte 0 and bit 8 clear
        bne .b
        lda $D011
        bmi .b
        rts

        ELSE
;---------------------------------------------------------------------------------------------- BBC Micro Model B
OSASCI  = $FFE3                 ; MOS: print the character in A (13 is CR then LF)
OSWRCH  = $FFEE
OSBYTE  = $FFF4
UNITS   = 2                     ; the self-timer counts microseconds: two processor cycles each
UVIA    = $FE60                 ; the user VIA (SHEILA &60): its two timers are the self-timer

        subroutine
putc:   jmp OSASCI

        subroutine
machine_init:
        lda UVIA+11
        sta acrsave
        rts

machine_exit:
        rts

; The timed span, BBC: the user VIA's timers, both counting at 1 MHz (the VIA is on the 1 MHz bus). Timer 2, in
; one-shot mode, counts down from $FFFF and keeps going through $FFFF: the time modulo 65,536 us, exactly. Timer 1
; runs free with latch $FEFE, a period of 65,280 us (the latch plus two); since 65,536 = 65,280 + 256, the
; difference between the two timers' elapsed counts grows by 256 us for every time timer 2 wraps, which counts the
; wraps (up to 254 of them, 16.6 seconds). Each timer is read high, low, high: if the two high bytes differ, the low
; byte says which belongs with it. Timer 2's low byte, the second read, is the instant measured.
        subroutine
timer_start:
        lda #%01100000
        sta UVIA+14             ; IER: timer 1 and timer 2 interrupts off
        lda acrsave
        and #%00011111
        ora #%01000000          ; ACR: timer 1 free-running (PB7 not driven), timer 2 one-shot (counts down on)
        sta UVIA+11
        lda #$FE
        sta UVIA+4              ; timer 1 low latch
        sta UVIA+5              ; timer 1 high latch and counter: running from $FEFE
        lda #$FF
        sta UVIA+8              ; timer 2 low latch
        sta UVIA+9              ; timer 2 counter $FFFF: running
        jsr read_timers
        lda RT2
        sta ST2
        lda RT2+1
        sta ST2+1
        lda RT1
        sta ST1
        lda RT1+1
        sta ST1+1
        rts

; six 1 MHz reads in a fixed order and spacing, so the start and the end read alike
        subroutine
read_timers:
        lda UVIA+9              ; timer 2 high
        sta RH1
        lda UVIA+8              ; timer 2 low: the instant
        sta RT2
        lda UVIA+9              ; timer 2 high again
        sta RH2
        lda UVIA+5              ; timer 1 high
        sta RH3
        lda UVIA+4              ; timer 1 low
        sta RT1
        lda UVIA+5              ; timer 1 high again
        sta RH4
        ; timer 2: the high byte that belongs with the low byte read
        lda RH1
        cmp RH2
        beq .t2same
        lda RT2
        bmi .t2late             ; low byte >= $80: read after the borrow, goes with the second high byte
        lda RH1
        jmp .t2set
.t2late lda RH2
        jmp .t2set
.t2same lda RH1
.t2set  sta RT2+1
        lda RH3
        cmp RH4
        beq .t1same
        lda RT1
        bmi .t1late
        lda RH3
        jmp .t1set
.t1late lda RH4
        jmp .t1set
.t1same lda RH3
.t1set  sta RT1+1
        rts

; timer 1's value as time since its last reload: $FEFE - v, and $FEFF for the one count it reads $FFFF
        subroutine
t1phase:                        ; in: A = low, X = high; out: A = low, X = high of the phase
        cpx #$FF
        bne .norm
        lda #$FF
        ldx #$FE
        rts
.norm   sta TMP
        stx TMP+1
        sec
        lda #$FE
        sbc TMP
        pha
        lda #$FE
        sbc TMP+1
        tax
        pla
        rts

        subroutine
timer_stop:
        jsr read_timers
        ; d2 = ST2 - RT2 (timer 2 counts down): the time modulo 65,536 us
        sec
        lda ST2
        sbc RT2
        sta D2
        lda ST2+1
        sbc RT2+1
        sta D2+1
        ; d1 = phase(RT1) - phase(ST1), modulo 65,280
        lda RT1
        ldx RT1+1
        jsr t1phase
        sta D1
        stx D1+1
        lda ST1
        ldx ST1+1
        jsr t1phase
        sta TMP
        stx TMP+1
        sec
        lda D1
        sbc TMP
        sta D1
        lda D1+1
        sbc TMP+1
        sta D1+1
        bcs .d1ok
        clc                     ; negative: add 65,280 ($FF00)
        lda D1+1
        adc #$FF
        sta D1+1
.d1ok   ; d2 reduced modulo 65,280 (d2 >= $FF00 is d2 - $FF00: its low byte)
        lda D2+1
        cmp #$FF
        bne .d2hi
        lda #0
.d2hi   sta TMP2
        ; k = round(((d1 - d2) mod 65,280) / 256), with 255 meaning 0
        sec
        lda D1
        sbc D2
        sta TMP
        lda D1+1
        sbc TMP2
        sta TMP+1
        bcs .dok
        clc
        lda TMP+1
        adc #$FF
        sta TMP+1
.dok    clc
        lda TMP
        adc #$80
        lda TMP+1
        adc #0
        cmp #$FF
        bne .kok
        lda #0
.kok    sta TRAW+2
        lda D2
        sta TRAW
        lda D2+1
        sta TRAW+1
        lda #0
        sta TRAW+3
        rts

        subroutine
timers_release:                 ; put the user VIA back as the MOS left it
        lda #%01100000
        sta UVIA+13             ; clear timer 1 and timer 2 flags
        lda acrsave
        sta UVIA+11
        rts

screen_for_run:
screen_after_run:
        rts

        subroutine
wait_frame:                     ; OSBYTE 19: wait for the vertical sync (interrupts on)
        lda #19
        jmp OSBYTE

        ENDIF
