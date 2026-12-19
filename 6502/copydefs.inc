; copydefs.inc: race 1 (copy 6,144 bytes) for the 6502, everything but the job itself. The source is the shared
; input (copy.bin) at SRC; the destination, cleared before every timed run, at DST. Both page-aligned, the
; same addresses on the C64 and the BBC, so the same instructions cross the same pages.
        IFNCONST SRC
SRC     = $2000
DST     = $3800
        ENDIF
COUNT   = 6144
src     = $70                   ; zero page pointers
dst     = $72
cnt     = $74

        IFNCONST COPY_CUSTOM
race_init:
race_report:
        rts
        ENDIF

        subroutine
race_pre:                       ; clear the destination (untimed)
        lda #<DST
        sta dst
        lda #>DST
        sta dst+1
        ldx #COUNT/256
        lda #0
        tay
.c      sta (dst),y
        iny
        bne .c
        inc dst+1
        dex
        bne .c
        rts

        subroutine
race_check:                    ; the destination must equal the source, byte for byte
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
.c      lda (src),y
        cmp (dst),y
        bne .bad
        iny
        bne .c
        inc src+1
        inc dst+1
        dex
        bne .c
        lda #1
        sta STATUS
        rts
.bad    lda #$FF
        sta STATUS
        rts

