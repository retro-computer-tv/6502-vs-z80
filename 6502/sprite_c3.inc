; race 3 way (c), 3 columns, rows 0..15 unrolled
        lda (p0),y
        and PM+0,x
        ora PP+0,x
        sta (p0),y
        lda (p1),y
        and PM+8,x
        ora PP+8,x
        sta (p1),y
        lda (p2),y
        and PM+16,x
        ora PP+16,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r0
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r0
        lda (p0),y
        and PM+24,x
        ora PP+24,x
        sta (p0),y
        lda (p1),y
        and PM+32,x
        ora PP+32,x
        sta (p1),y
        lda (p2),y
        and PM+40,x
        ora PP+40,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r1
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r1
        lda (p0),y
        and PM+48,x
        ora PP+48,x
        sta (p0),y
        lda (p1),y
        and PM+56,x
        ora PP+56,x
        sta (p1),y
        lda (p2),y
        and PM+64,x
        ora PP+64,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r2
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r2
        lda (p0),y
        and PM+72,x
        ora PP+72,x
        sta (p0),y
        lda (p1),y
        and PM+80,x
        ora PP+80,x
        sta (p1),y
        lda (p2),y
        and PM+88,x
        ora PP+88,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r3
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r3
        lda (p0),y
        and PM+96,x
        ora PP+96,x
        sta (p0),y
        lda (p1),y
        and PM+104,x
        ora PP+104,x
        sta (p1),y
        lda (p2),y
        and PM+112,x
        ora PP+112,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r4
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r4
        lda (p0),y
        and PM+120,x
        ora PP+120,x
        sta (p0),y
        lda (p1),y
        and PM+128,x
        ora PP+128,x
        sta (p1),y
        lda (p2),y
        and PM+136,x
        ora PP+136,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r5
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r5
        lda (p0),y
        and PM+144,x
        ora PP+144,x
        sta (p0),y
        lda (p1),y
        and PM+152,x
        ora PP+152,x
        sta (p1),y
        lda (p2),y
        and PM+160,x
        ora PP+160,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r6
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r6
        lda (p0),y
        and PM+168,x
        ora PP+168,x
        sta (p0),y
        lda (p1),y
        and PM+176,x
        ora PP+176,x
        sta (p1),y
        lda (p2),y
        and PM+184,x
        ora PP+184,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r7
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r7
        lda (p0),y
        and PM+192,x
        ora PP+192,x
        sta (p0),y
        lda (p1),y
        and PM+200,x
        ora PP+200,x
        sta (p1),y
        lda (p2),y
        and PM+208,x
        ora PP+208,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r8
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r8
        lda (p0),y
        and PM+216,x
        ora PP+216,x
        sta (p0),y
        lda (p1),y
        and PM+224,x
        ora PP+224,x
        sta (p1),y
        lda (p2),y
        and PM+232,x
        ora PP+232,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r9
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r9
        lda (p0),y
        and PM+240,x
        ora PP+240,x
        sta (p0),y
        lda (p1),y
        and PM+248,x
        ora PP+248,x
        sta (p1),y
        lda (p2),y
        and PM+256,x
        ora PP+256,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r10
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r10
        lda (p0),y
        and PM+264,x
        ora PP+264,x
        sta (p0),y
        lda (p1),y
        and PM+272,x
        ora PP+272,x
        sta (p1),y
        lda (p2),y
        and PM+280,x
        ora PP+280,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r11
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r11
        lda (p0),y
        and PM+288,x
        ora PP+288,x
        sta (p0),y
        lda (p1),y
        and PM+296,x
        ora PP+296,x
        sta (p1),y
        lda (p2),y
        and PM+304,x
        ora PP+304,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r12
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r12
        lda (p0),y
        and PM+312,x
        ora PP+312,x
        sta (p0),y
        lda (p1),y
        and PM+320,x
        ora PP+320,x
        sta (p1),y
        lda (p2),y
        and PM+328,x
        ora PP+328,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r13
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r13
        lda (p0),y
        and PM+336,x
        ora PP+336,x
        sta (p0),y
        lda (p1),y
        and PM+344,x
        ora PP+344,x
        sta (p1),y
        lda (p2),y
        and PM+352,x
        ora PP+352,x
        sta (p2),y
        iny
        cpy #8
        bne .c3r14
        ldy #0
        clc
        lda p0
        adc #<320
        sta p0
        lda p0+1
        adc #>320
        sta p0+1
        clc
        lda p1
        adc #<320
        sta p1
        lda p1+1
        adc #>320
        sta p1+1
        clc
        lda p2
        adc #<320
        sta p2
        lda p2+1
        adc #>320
        sta p2+1
.c3r14
        lda (p0),y
        and PM+360,x
        ora PP+360,x
        sta (p0),y
        lda (p1),y
        and PM+368,x
        ora PP+368,x
        sta (p1),y
        lda (p2),y
        and PM+376,x
        ora PP+376,x
        sta (p2),y
