; Race 1, way (b), the idiomatic way: an indexed loop over pages. Y steps through a page with (zp),Y, then the two
; pointers' high bytes move on a page; X counts the 24 pages.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "copydefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "COPY 6144 BYTES, WAY B (PAGES)",0
        rts

        org $1A00               ; the job at the same address on both machines (see race.inc)
        subroutine
job:
job_begin:
        nop
        lda #<SRC
        sta src
        lda #>SRC
        sta src+1
        lda #<DST
        sta dst
        lda #>DST
        sta dst+1
        ldx #COUNT/256
        ldy #0
.loop   lda (src),y
        sta (dst),y
        iny
        bne .loop
        inc src+1
        inc dst+1
        dex
        bne .loop
job_end:
        nop
        rts

        include "vars.inc"
        org SRC
        incbin "copy.bin"
