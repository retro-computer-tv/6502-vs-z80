; race 6 way (c), pass 1 (low bytes)
        adc DATA+0,x
        bcc .l0
        inc t1
        bne .lm0
        inc t2
.lm0   clc
.l0
        adc DATA+256,x
        bcc .l1
        inc t1
        bne .lm1
        inc t2
.lm1   clc
.l1
        adc DATA+512,x
        bcc .l2
        inc t1
        bne .lm2
        inc t2
.lm2   clc
.l2
        adc DATA+768,x
        bcc .l3
        inc t1
        bne .lm3
        inc t2
.lm3   clc
.l3
        adc DATA+1024,x
        bcc .l4
        inc t1
        bne .lm4
        inc t2
.lm4   clc
.l4
        adc DATA+1280,x
        bcc .l5
        inc t1
        bne .lm5
        inc t2
.lm5   clc
.l5
        adc DATA+1536,x
        bcc .l6
        inc t1
        bne .lm6
        inc t2
.lm6   clc
.l6
        adc DATA+1792,x
        bcc .l7
        inc t1
        bne .lm7
        inc t2
.lm7   clc
.l7
