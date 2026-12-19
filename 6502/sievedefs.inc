; sievedefs.inc: race 4 (BYTE's sieve of Eratosthenes, Gilbreath, September 1981: 8,191 flags, ten iterations,
; 1,899 primes) for the 6502, everything but the job. The algorithm, as BYTE printed it:
;   for each of 10 iterations: count = 0; flags 0..8190 all set; for i = 0 to 8190: if flag i is set:
;   prime = i + i + 3, k = i + prime, while k <= 8190 { flag k = 0, k = k + prime }, count = count + 1.
; The flags are bytes (1 set, 0 crossed out) at FLAGS, so flag i is at FLAGS + i: $2001 to $3FFF on both machines.
; The check: the last iteration's count is 1,899.
FLAGS   = $2001
FLAGEND = FLAGS+8190            ; $3FFF, the address of flag 8,190
count   = $70
i       = $72
prime   = $74
kp      = $76                   ; the address of flag k
ip      = $78                   ; the address of flag i
iter    = $7A
pp      = $7B                   ; page pointer (way c)
t0      = $7D

race_init:
race_pre:
        rts

        subroutine
race_check:
        lda count
        sta OUT
        lda count+1
        sta OUT+1
        lda count
        cmp #<1899
        bne .bad
        lda count+1
        cmp #>1899
        bne .bad
        lda #1
        sta STATUS
        rts
.bad    lda #$FF
        sta STATUS
        rts

        subroutine
race_report:
        jsr pstr
        dc.b 13,"PRIMES ",0
        lda count
        sta NUM
        lda count+1
        sta NUM+1
        lda #0
        sta NUM+2
        sta NUM+3
        jsr print_u32
        jsr pstr
        dc.b " (10 ITERATIONS)",0
        rts
