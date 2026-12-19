; words.inc: what each program puts on the screen before and after its race, and how it is run.
; build.py defines P_<PROGRAM> for the program being assembled; race.inc includes this file.
;   RUNS   how many times the job runs between the timer's start and stop (the count is per job)
;   LEAD   frames the title stays up before GO
;   VAR    the long loop (loop.asm, interrupts.asm): 1
;   PLAIN  1: lines printed one under another, then back to BASIC (the long loop)
;   SPRITE_GRID  1: the sprite race, 100 places on the screen

        IFCONST P_COPY_A
RUNS    = 100
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "COPY 6,144 BYTES",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "ONE BYTE AT A TIME",0
        ldx #7
        ldy #4
        jsr at
        jsr pstr
        dc.b "100 TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A COPY",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        rts
        ENDIF

        IFCONST P_COPY_B
RUNS    = 100
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "COPY 6,144 BYTES",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "ONE PAGE AFTER ANOTHER",0
        ldx #7
        ldy #4
        jsr at
        jsr pstr
        dc.b "100 TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A COPY",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        rts
        ENDIF

        IFCONST P_COPY_C
RUNS    = 100
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "COPY 6,144 BYTES",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "24 PAGES SIDE BY SIDE",0
        ldx #7
        ldy #4
        jsr at
        jsr pstr
        dc.b "100 TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A COPY",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        rts
        ENDIF

        IFCONST P_MUL_C
RUNS    = 1
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "65,536 MULTIPLICATIONS",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "THE QUICKER PROGRAM",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        rts
        ENDIF

        IFCONST P_SUM_B
RUNS    = 100
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "ADD 1,024 NUMBERS",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "ONE AFTER ANOTHER",0
        ldx #7
        ldy #4
        jsr at
        jsr pstr
        dc.b "100 TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A SUM",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        ldx #20
        ldy #4
        jsr at
        jsr pstr
        dc.b "TOTAL ",0
        ldx #2
.t      lda t0,x
        sta NUM,x
        dex
        bpl .t
        lda #0
        sta NUM+3
        jmp print_u32
        rts
        ENDIF

        IFCONST P_SUM_C
RUNS    = 100
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "ADD 1,024 NUMBERS",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "LOW HALVES, THEN HIGH HALVES",0
        ldx #7
        ldy #4
        jsr at
        jsr pstr
        dc.b "100 TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A SUM",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        ldx #20
        ldy #4
        jsr at
        jsr pstr
        dc.b "TOTAL ",0
        ldx #2
.t      lda t0,x
        sta NUM,x
        dex
        bpl .t
        lda #0
        sta NUM+3
        jmp print_u32
        rts
        ENDIF

        IFCONST P_SIEVE_C
RUNS    = 1
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 0
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "SIEVE OF ERATOSTHENES",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "8,191 FLAGS, TEN TIMES OVER",0
        rts
        subroutine
show_go:
        ldx #10
        ldy #4
        jsr at
        jsr pstr
        dc.b "GO",0
        rts
        subroutine
show_result:
        IF MACHINE == 1
        lda #5                  ; from here in white
        jsr CHROUT
        ENDIF
        ldx #13
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #16
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS",0
        ldx #18
        ldy #4
        jsr at
        jsr seconds
        ldx #20
        ldy #4
        jsr at
        lda count
        sta NUM
        lda count+1
        sta NUM+1
        lda #0
        sta NUM+2
        sta NUM+3
        jsr print_u32
        jsr pstr
        dc.b " PRIMES",0
        rts
        ENDIF

        IFCONST P_SPRITE_C
RUNS    = 50
LEAD    = 190
VAR     = 0
PLAIN = 0
SPRITE_GRID = 1
        subroutine
show_title:
        ldx #3
        ldy #4
        jsr at
        jsr pstr
        dc.b "5,000 SPRITES",0
        ldx #5
        ldy #4
        jsr at
        jsr pstr
        dc.b "16 BY 16 PIXELS, WITH A MASK",0
        rts
        subroutine
show_go:
        rts
        subroutine
show_result:
        ldx #21
        ldy #4
        jsr at
        jsr pstr
        dc.b "FINISHED",0
        ldx #22
        ldy #4
        jsr at
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS A SPRITE",0
        ldx #23
        ldy #4
        jsr at
        jsr seconds
        rts
        ENDIF

        IFCONST P_LOOP
RUNS    = 1
        IF MACHINE == 1
LEAD    = 50
        ELSE
LEAD    = 40
        ENDIF
VAR     = 1
PLAIN = 1
SPRITE_GRID = 0
        subroutine
show_title:
        jsr pstr
        IF MACHINE == 1
        dc.b 13,"THE SAME LOOP, SCREEN ",0
        lda CFG_SCREEN
        bne .on
        jsr pstr
        dc.b "OFF",13,0
        rts
.on     jsr pstr
        dc.b "ON",13,0
        ELSE
        dc.b 13,"THE SAME LOOP",13,0
        ENDIF
        rts
        subroutine
show_go:
        rts
        subroutine
show_result:
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS",13,0
        jsr seconds
        jmp newline
        ENDIF

        IFCONST P_INTERRUPTS
RUNS    = 1
LEAD    = 0
VAR     = 1
PLAIN = 1
SPRITE_GRID = 0
        subroutine
show_title:
        rts                     ; nothing first: the loop starts as soon after RETURN as it can
        subroutine
show_go:
        rts
        subroutine
show_result:
        jsr newline
        jsr print_u32
        jsr pstr
        dc.b " CLOCK TICKS",13,0
        sec
        lda V+0
        sta NUM+0
        lda V+1
        sta NUM+1
        lda V+2
        sta NUM+2
        lda V+3
        sta NUM+3
        asl NUM
        rol NUM+1
        rol NUM+2
        rol NUM+3
        sec
        lda NUM+0
        sbc #$D0
        sta NUM+0
        lda NUM+1
        sbc #$C6
        sta NUM+1
        lda NUM+2
        sbc #$6E
        sta NUM+2
        lda NUM+3
        sbc #$00
        sta NUM+3
        jsr print_u32
        jsr pstr
        dc.b " OF THEM ON INTERRUPTS",13,0
        rts
        ENDIF
