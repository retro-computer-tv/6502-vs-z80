; race 6 way (c), pass 2 (high bytes)
        adc DATA+1,x
        bcc .h0
        inc t2
        clc
.h0
        adc DATA+257,x
        bcc .h1
        inc t2
        clc
.h1
        adc DATA+513,x
        bcc .h2
        inc t2
        clc
.h2
        adc DATA+769,x
        bcc .h3
        inc t2
        clc
.h3
        adc DATA+1025,x
        bcc .h4
        inc t2
        clc
.h4
        adc DATA+1281,x
        bcc .h5
        inc t2
        clc
.h5
        adc DATA+1537,x
        bcc .h6
        inc t2
        clc
.h6
        adc DATA+1793,x
        bcc .h7
        inc t2
        clc
.h7
