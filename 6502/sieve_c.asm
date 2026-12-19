; Race 4, way (c), fast: the same algorithm and the same flags, written for speed. The flags are set by a loop
; unrolled across the 32 pages (STA abs,X). The scan reads the flags with LDA abs,Y, its page byte changed in the
; instruction itself (self-modifying code), 11 cycles a flag. A flag's prime is 2 x its address - $3FFF and its
; first strike is its address + prime (flag i is at $2001 + i). For a prime under 256 the strike loop is STX abs
; with the address changed in place (X = 0): STX, LDA, ADC #prime, STA, BCC, 17 cycles a strike, the page byte
; checked only when the address crosses a page. Bigger primes, which strike rarely, use a 16-bit loop.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "sievedefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "SIEVE, WAY C",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda #10
        sta iter
.iter   lda #1                  ; set the flags: 31 pages of 256...
        ldx #0
.fill
PG      SET 0
        REPEAT 31
        sta FLAGS+PG*256,x
PG      SET PG+1
        REPEND
        inx
        bne .fill
        ldx #255                ; ...and the last 255
.fl2    sta FLAGS+31*256-1,x
        dex
        bne .fl2
        lda #0
        sta count
        sta count+1
        lda #>FLAGS
        sta .scanp+2
        ldy #<FLAGS
.scanp  lda $FF00,y             ; the page byte is set above and as the scan moves on
        bne .prime
.next   iny
        bne .scanp
        inc .scanp+2
        lda .scanp+2
        cmp #>[FLAGEND+1]
        bne .scanp
        dec iter
        beq .done
        jmp .iter
.done   jmp .end

.prime  inc count               ; this flag is a prime
        bne .c1
        inc count+1
.c1     sty t0                  ; prime = 2 x address - $3FFF
        tya
        asl
        sta prime
        lda .scanp+2
        sta t0+1
        rol
        sta prime+1
        sec
        lda prime
        sbc #<$3FFF
        sta prime
        lda prime+1
        sbc #>$3FFF
        sta prime+1
        clc                     ; first strike: address + prime
        lda t0
        adc prime
        sta kp
        lda t0+1
        adc prime+1
        sta kp+1
        cmp #>[FLAGEND+1]       ; past the last flag already?
        bcs .next
        lda prime+1
        bne .big
        lda kp                  ; a prime under 256: STX abs, the address changed in place
        sta .sm+1
        lda kp+1
        sta .sm+2
        lda prime
        sta .add+1
        ldx #0
        clc
.sm     stx $FFFF
        lda .sm+1
.add    adc #0
        sta .sm+1
        bcc .sm
        inc .sm+2               ; the next page
        lda .sm+2
        cmp #>[FLAGEND+1]
        clc
        bne .sm
        ldy t0                  ; back to the scan where it was
        jmp .next
.big    ldy #0                  ; a prime of 256 or more: 16-bit steps
        tya
.bloop  sta (kp),y
        clc
        lda kp
        adc prime
        sta kp
        lda kp+1
        adc prime+1
        sta kp+1
        cmp #>[FLAGEND+1]
        lda #0
        bcc .bloop
        ldy t0
        jmp .next
.end
job_end:
        nop
        rts

        include "vars.inc"
