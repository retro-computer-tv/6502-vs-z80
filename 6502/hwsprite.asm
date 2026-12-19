; hwsprite.asm: the C64's hardware sprite gliding over a screen of text. Fifty times a second, in the border below
; the picture, sprite 0 is given its next place: eight instructions, 27 cycles. CIA 2's timer A times them each time,
; less the same reading with nothing between, and the figure goes on the screen as it is read.
; hwpath.inc holds the 256 places and the sprite's shape, the sprite race's own 16 x 16 pixels.
        processor 6502
        org $1000
sx      = $FB
sy      = $FD
n       = $02                   ; the place in the path
EMPTY   = $03                   ; the empty reading
CHROUT  = $FFD2
ROW0    = $0400

start:  lda #147                ; the screen cleared
        jsr CHROUT
        ldx #0
.t      lda words,x
        beq .td
        jsr CHROUT
        inx
        bne .t
.td     sei
        ldx #62
.s      lda shape,x
        sta $0340,x
        dex
        bpl .s
        lda #13
        sta $07F8
        lda #1
        sta $D027               ; white
        lda #0
        sta $D017
        sta $D01D
        sta $D01B               ; in front of the text
        sta $D010
        sta n
        ldx #5
.m      sta moves,x
        dex
        bpl .m
        tax
        jsr aim
        jsr move                ; its first place, then shown
        lda #1
        sta $D015
        lda #$7F
        sta $DD0D
        ldx #50                 ; a second before it moves
.w      jsr border
        dex
        bne .w
go_mark:
frame:  jsr border
        jsr time_empty
        jsr time_move
        sec
        lda EMPTY
        sbc ticks
        sta ticks
        jsr show
        inc n
        ldx n
        jsr aim
        jmp frame

; wait for raster line 251, the first below the picture
        subroutine
border: lda #250
.a      cmp $D012
        bne .a
.b      cmp $D012
        beq .b
        rts

aim:    lda xlo,x
        sta sx
        lda xhi,x
        sta sx+1
        lda ypos,x
        sta sy
        rts

        MAC START               ; timer A from 255, counting cycles
        lda #255
        sta $DD04
        lda #0
        sta $DD05
        lda #%00010001
        sta $DD0E
        ENDM
        MAC STOP
        lda #0
        sta $DD0E
        lda $DD04
        ENDM

time_empty:
        START
        STOP
        sta EMPTY
        rts

time_move:
        START
move_begin:
        lda sx                  ; move sprite 0 to (x, y)
        sta $D000
        lda sy
        sta $D001
        lda $D010
        and #%11111110
        ora sx+1
        sta $D010
move_end:
        STOP
        sta ticks
        rts

move:   lda sx
        sta $D000
        lda sy
        sta $D001
        lda $D010
        and #%11111110
        ora sx+1
        sta $D010
        rts

; the ticks (up to 99) and one more move, straight into screen memory
        subroutine
show:   lda ticks
        ldx #$30
.ten    cmp #10
        bcc .u
        sbc #10
        inx
        bne .ten
.u      ora #$30
        sta ROW0+20*40+5
        stx ROW0+20*40+4
        ldx #3                  ; four digits
.i      inc moves,x
        lda moves,x
        cmp #10
        bcc .p
        lda #0
        sta moves,x
        dex
        bpl .i
.p      ldx #0                  ; leading zeros as spaces
.z      lda moves,x
        bne .d
        lda #$20
        sta ROW0+22*40+2,x
        inx
        cpx #3
        bne .z
.d      lda moves,x
        ora #$30
        sta ROW0+22*40+2,x
        inx
        cpx #4
        bne .d
        rts

ticks   dc.b 0
moves   ds.b 6
words   dc.b 13,13,13,"    ONE HARDWARE SPRITE",13,13,"    MOVED 50 TIMES A SECOND"
        dc.b 13,13,13,13,13,13,13,13,13,13,13,13,13,13,13,5,"       CLOCK TICKS A MOVE",13,13,"       MOVES",0
        include "hwpath.inc"
