; print.inc: what the races print: the count its timer made, with commas, and the seconds it comes to.
; On the C64 in the sprite race the screen is a bitmap, so its letters are drawn there from the character ROM.

BPUT    = $FB                   ; C64, the sprite race: where the next letter goes in the bitmap
BGLYPH  = $FD

; pstr: print the zero-terminated string that follows the JSR, then carry on after it
        subroutine
pstr:   pla
        sta $8E
        pla
        sta $8F
.next   inc $8E
        bne .get
        inc $8F
.get    ldy #0
        lda ($8E),y
        beq .done
        jsr fputc
        jmp .next
.done   lda $8F
        pha
        lda $8E
        pha
        rts

newline:
        lda #13
        subroutine
fputc:
        IF MACHINE == 1 && SPRITE_GRID
        sta FTMP
        lda $D011
        and #%00100000
        beq .text
        txa
        pha
        tya
        pha
        lda FTMP
        and #$3F                ; its screen code ($41-$5A to 1-26; space to ? as they are)
        sta BGLYPH
        lda #0
        asl BGLYPH
        asl BGLYPH
        asl BGLYPH
        rol                     ; codes 32 to 63 are in the ROM's second page
        ora #$D0
        sta BGLYPH+1
        sei
        lda $01
        pha
        lda #$33                ; the character ROM at $D000
        sta $01
        ldy #7
.c      lda (BGLYPH),y
        sta (BPUT),y
        dey
        bpl .c
        pla
        sta $01
        cli
        clc
        lda BPUT
        adc #8
        sta BPUT
        bcc .nc
        inc BPUT+1
.nc     pla
        tay
        pla
        tax
        rts
.text   lda FTMP
        ENDIF
        jmp putc

; the cursor to row X, column Y
        subroutine
at:
        IF MACHINE == 1
        IF SPRITE_GRID
        lda $D011
        and #%00100000
        beq .text
        lda atlo-20,x           ; rows 20 to 24 of the bitmap at $6000, column 4
        sta BPUT
        lda athi-20,x
        sta BPUT+1
        rts
atlo    dc.b <[$6000+20*320+32],<[$6000+21*320+32],<[$6000+22*320+32],<[$6000+23*320+32],<[$6000+24*320+32]
athi    dc.b >[$6000+20*320+32],>[$6000+21*320+32],>[$6000+22*320+32],>[$6000+23*320+32],>[$6000+24*320+32]
.text
        ENDIF
        clc
        jmp $FFF0               ; KERNAL PLOT
        ELSE
        lda #31                 ; VDU 31, column, row
        jsr OSWRCH
        tya
        jsr OSWRCH
        txa
        jmp OSWRCH
        ENDIF

        subroutine
clear:
        IF MACHINE == 1
        lda #147
        jmp CHROUT
        ELSE
        ldx #0
.v      lda vduclr,x
        jsr OSWRCH
        inx
        cpx #11
        bne .v
        rts
vduclr  dc.b 12,23,1,0,0,0,0,0,0,0,0    ; the screen cleared, the cursor off
        ENDIF

; print NUM (32 bits) in decimal, with commas
        subroutine
print_u32:
        lda #0
        sta PZ
        ldx #0
.digit  ldy #0
.sub    sec
        lda NUM
        sbc p10_0,x
        sta T4
        lda NUM+1
        sbc p10_1,x
        sta T4+1
        lda NUM+2
        sbc p10_2,x
        sta T4+2
        lda NUM+3
        sbc p10_3,x
        bcc .out
        sta NUM+3
        lda T4+2
        sta NUM+2
        lda T4+1
        sta NUM+1
        lda T4
        sta NUM
        iny
        bne .sub
.out    sty FDIG
        tya
        bne .show
        lda PZ
        beq .skip
.show   stx PX
        lda PZ                  ; a comma before the 9th, 6th and 3rd digit from the end, once a digit is out
        beq .nc
        cpx #1
        beq .put
        cpx #4
        beq .put
        cpx #7
        bne .nc
.put    lda #","
        jsr fputc
.nc     lda FDIG
        ora #$30
        jsr fputc
        ldx PX
        lda #1
        sta PZ
.skip   inx
        cpx #9
        bne .digit
        lda NUM
        ora #$30
        jmp fputc

p10_0   dc.b $00,$00,$80,$40,$A0,$10,$E8,$64,$0A
p10_1   dc.b $CA,$E1,$96,$42,$86,$27,$03,$00,$00
p10_2   dc.b $9A,$F5,$98,$0F,$01,$00,$00,$00,$00
p10_3   dc.b $3B,$05,$00,$00,$00,$00,$00,$00,$00

; NUM = NUM / DV, the remainder in RM
        subroutine
div_u32:
        lda #0
        sta RM
        sta RM+1
        sta RM+2
        ldx #32
.loop   asl NUM
        rol NUM+1
        rol NUM+2
        rol NUM+3
        rol RM
        rol RM+1
        rol RM+2
        sec
        lda RM
        sbc DV
        tay
        lda RM+1
        sbc DV+1
        pha
        lda RM+2
        sbc DV+2
        bcc .no
        sta RM+2
        pla
        sta RM+1
        sty RM
        inc NUM
        bne .next
.no     pla
.next   dex
        bne .loop
        rts

; NUM = NUM / DV to the nearest whole number
        subroutine
div_round:
        lda DV+2
        lsr
        sta RM+2
        lda DV+1
        ror
        sta RM+1
        lda DV
        ror
        clc
        adc NUM
        sta NUM
        lda RM+1
        adc NUM+1
        sta NUM+1
        lda RM+2
        adc NUM+2
        sta NUM+2
        bcc .n
        inc NUM+3
.n      jmp div_u32

; V = the timer's reading less the empty span's, in the machine's units; NUM = one job's count in processor cycles
        subroutine
count_num:
        sec
        ldx #0
        ldy #4
.s      lda TRAW,x
        sbc CAL,x
        sta V,x
        sta NUM,x
        inx
        dey
        bne .s
        IF UNITS == 2           ; the BBC's timer counts microseconds: two cycles each
        asl NUM
        rol NUM+1
        rol NUM+2
        rol NUM+3
        ENDIF
        lda #0
        sta DV+2
        IF SPRITE_GRID          ; 100 places, CFG_LOOP draws at each
        sta DV
        sta DV+1
        ldx CFG_LOOP
.h      clc
        lda DV
        adc #100
        sta DV
        bcc .nh
        inc DV+1
.nh     dex
        bne .h
        ELSE
        lda CFG_LOOP
        sta DV
        lda CFG_LOOP+1
        sta DV+1
        ENDIF
        jmp div_round

; the seconds V comes to, to the nearest hundredth, and the word
        subroutine
seconds:
        ldx #3
.t      lda V,x
        sta NUM,x
        sta FTMP,x
        dex
        bpl .t
        IF UNITS == 1           ; cycles at 985,248 Hz: hundredths = cycles x 25 / 246,312
        jsr .dbl                ; 25 = ((1 x 2 + 1) x 2 x 2 x 2) + 1
        jsr .add
        jsr .dbl
        jsr .dbl
        jsr .dbl
        jsr .add
        lda #<246312
        sta DV
        lda #>[246312&$FFFF]
        sta DV+1
        lda #[246312>>16]
        sta DV+2
        ELSE                    ; microseconds: hundredths = microseconds / 10,000
        lda #<10000
        sta DV
        lda #>10000
        sta DV+1
        lda #0
        sta DV+2
        ENDIF
        jsr div_round
        lda #100
        sta DV
        lda #0
        sta DV+1
        sta DV+2
        jsr div_u32
        lda RM
        sta FHUN
        jsr print_u32
        lda #"."
        jsr fputc
        lda FHUN
        ldx #$30
.ten    cmp #10
        bcc .u
        sbc #10
        inx
        bne .ten
.u      sta FHUN
        txa
        jsr fputc
        lda FHUN
        ora #$30
        jsr fputc
        jsr pstr
        dc.b " SECONDS",0
        rts
        IF UNITS == 1
.dbl    asl NUM
        rol NUM+1
        rol NUM+2
        rol NUM+3
        rts
.add    clc
        ldx #0
        ldy #4
.av     lda NUM,x
        adc FTMP,x
        sta NUM,x
        inx
        dey
        bne .av
        rts
        ENDIF
