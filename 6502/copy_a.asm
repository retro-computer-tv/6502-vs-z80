; Race 1, way (a), the manual's way: one byte at a time, as the 6502's instruction set describes it. Two 16-bit
; pointers and a 16-bit count kept in zero page, each stepped by hand after every byte; Y stays 0, so (zp),Y is
; used as plain indirect addressing.
        processor 6502
RACE_ORG = $1800
        org $1000
        include "race.inc"
        include "copydefs.inc"

        subroutine
race_title:
        jsr pstr
        dc.b "COPY 6144 BYTES, WAY A (MANUAL)",0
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
        lda #<COUNT
        sta cnt
        lda #>COUNT
        sta cnt+1
        ldy #0
.loop   lda (src),y             ; one byte
        sta (dst),y
        inc src                 ; source pointer + 1
        bne .s1
        inc src+1
.s1     inc dst                 ; destination pointer + 1
        bne .s2
        inc dst+1
.s2     lda cnt                 ; count - 1
        bne .s3
        dec cnt+1
.s3     dec cnt
        lda cnt                 ; until the count is 0
        ora cnt+1
        bne .loop
job_end:
        nop
        rts

        include "vars.inc"
        org SRC
        incbin "copy.bin"
