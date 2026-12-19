; Race 3, way (c), the fastest period way: pre-shifted copies. The picture and mask are stored already shifted for
; each of the 8 values of x AND 7 (768 bytes: 8 shifts x 16 rows x 3 bytes x picture and mask), so drawing a byte
; is LDA (p),Y / AND mask,X / ORA picture,X / STA (p),Y with X the shift. Three pointers (the three columns) start
; at the character row's base; Y is the line within the cell; the 16 rows are unrolled, and when Y reaches 8 the
; pointers move down 320. At x AND 7 = 0 the sprite covers two columns, not three, and a two-column copy is used.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "spritedefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "SPRITE 16X16 MASKED, WAY C (PRESHIFTED)",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda sx
        and #$F8
        sta t0
        ldy sy
        clc
        lda CLO,y
        adc t0
        sta p0
        lda CHI,y
        adc sx+1
        sta p0+1
        lda p0
        adc #8
        sta p1
        lda p0+1
        adc #0
        sta p1+1
        lda p0
        adc #16
        sta p2
        lda p0+1
        adc #0
        sta p2+1
        tya
        and #7
        tay
        lda sx
        and #7
        tax
        bne .three
        jmp .two
.three
        include "sprite_c3.inc"
        jmp .done
.two
        include "sprite_c2.inc"
.done
job_end:
        nop
        rts

        include "vars.inc"
        include "spritedata.inc"
