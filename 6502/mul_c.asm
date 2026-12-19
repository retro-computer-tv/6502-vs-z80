; Race 2, way (c): a table of quarter squares. a x b = sq(a + b) - sq(a - b), with sq(n) = n x n / 4 rounded down
; (exact: a + b and a - b are both even or both odd). Two tables of sq (low bytes and high bytes): SQ1 for n 0 to
; 511 and SQ2 for n - 255, 2,048 bytes in all, each page-aligned. a goes into the low byte of four zero-page pointers
; (SQ1 + a, and SQ2 + 255 - a for b - a); b is Y; four (zp),Y reads and one subtraction give the 16-bit product.
; 54 cycles with the JSR and RTS, plus 2 when a + b > 255 and 2 when b > a (a read that crosses a page).
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "muldefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "MULTIPLY ALL 65536 PAIRS, WAY C",13,"(QUARTER SQUARES)",0
        rts

        subroutine
mul_setup:                      ; the pointers' high bytes: the tables' pages
        lda #>SQ1L
        sta p1+1
        lda #>SQ2L
        sta p2+1
        lda #>SQ1H
        sta p3+1
        lda #>SQ2H
        sta p4+1
        rts

        subroutine
mul_one:                        ; for the check: (ma, mb) -> prod
        lda ma
        ldy mb
        jmp mul_c

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda #0
        sta ma
.outer  ldy #0
.inner  lda ma
mul_call:
        jsr mul_c
mul_ret:
        iny
        bne .inner
mul_next:
        inc ma
        bne .outer
job_end:
        nop
        rts

; A x Y -> prod (low, high). A is used; X and Y are kept.
        subroutine
mul_c:
mul_entry:
        sta p1                  ; SQ1L + a
        sta p3                  ; SQ1H + a
        eor #$FF
        sta p2                  ; SQ2L + 255 - a
        sta p4                  ; SQ2H + 255 - a
        sec
        lda (p1),y              ; sq(a + b), low
        sbc (p2),y              ; - sq(b - a), low
        sta prod
        lda (p3),y              ; high
        sbc (p4),y
        sta prod+1
        rts

        include "vars.inc"
        org $2000
        include "squares.inc"
