; words.asm: what each program puts on the screen. build.py defines W_<PROGRAM> for the program being assembled.
; In each string, 22,row,column moves the print position first.

    IFDEF W_MUL
show_title:
    call pstr
    db 22,3,2,"65,536 MULTIPLICATIONS",0
    call pstr
    db 22,5,2,"0 X 0 UP TO 255 X 255",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_MULQ
show_title:
    call pstr
    db 22,3,2,"65,536 MULTIPLICATIONS",0
    call pstr
    db 22,5,2,"THE QUICKER PROGRAM",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_COPY_A
show_title:
    call pstr
    db 22,3,2,"COPY 6,144 BYTES",0
    call pstr
    db 22,5,2,"ONE BYTE AT A TIME",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_COPY_B
show_title:
    call pstr
    db 22,3,2,"COPY 6,144 BYTES",0
    call pstr
    db 22,5,2,"WITH LDIR, THE BLOCK COPY",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_COPY_C
show_title:
    call pstr
    db 22,3,2,"COPY 6,144 BYTES",0
    call pstr
    db 22,5,2,"24 LDI INSTRUCTIONS A PASS",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_COPY_STACK
show_title:
    call pstr
    db 22,3,2,"COPY 6,144 BYTES",0
    call pstr
    db 22,5,2,"WITH THE STACK: POP, PUSH",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_SUM_B
show_title:
    call pstr
    db 22,3,2,"ADD 1,024 NUMBERS",0
    call pstr
    db 22,5,2,"A BYTE AT A TIME",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    call pstr
    db 22,16,2,"TOTAL ",0
    ld hl,(total)
    ld (num32),hl
    ld a,(total+2)
    ld l,a
    ld h,0
    ld (num32+2),hl
    call pnum32c
    ret
    ENDIF

    IFDEF W_SUM_C
show_title:
    call pstr
    db 22,3,2,"ADD 1,024 NUMBERS",0
    call pstr
    db 22,5,2,"WITH THE STACK: POP, ADD",0
    call pstr
    db 22,7,2,"100 TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    call pstr
    db 22,16,2,"TOTAL ",0
    ld hl,(total)
    ld (num32),hl
    ld a,(total+2)
    ld l,a
    ld h,0
    ld (num32+2),hl
    call pnum32c
    ret
    ENDIF

    IFDEF W_SIEVE
show_title:
    call pstr
    db 22,3,2,"SIEVE OF ERATOSTHENES",0
    call pstr
    db 22,5,2,"8,191 FLAGS, TEN TIMES OVER",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    call pstr
    db 22,16,2,"",0
    ld hl,(count)
    ld (num32),hl
    ld hl,0
    ld (num32+2),hl
    call pnum32c
    call pstr
    db " PRIMES",0
    ret
    ENDIF

    IFDEF W_SPRITE
show_title:
    call pstr
    db 22,3,2,"5,000 SPRITES",0
    call pstr
    db 22,5,2,"16 BY 16 PIXELS, WITH A MASK",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,21,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_SCREENCOPY
show_title:
    call pstr
    db 22,3,2,"COPY",0
    ret
show_go:
    call pstr
    db 22,10,2,"GO",0
    ret
show_done:
    call pstr
    db 22,13,2,"FINISHED",0
    ret
show_result:
    ret
    ENDIF

    IFDEF W_STRIPE
show_title:
    call pstr
    db 22,7,7,"ADD 1,024 NUMBERS",0
    call pstr
    db 22,9,7,"ONCE EVERY PICTURE",0
    call pstr
    db 22,13,6,"THE BORDER IS YELLOW",0
    call pstr
    db 22,15,9,"WHILE IT ADDS",0
    ret
    ENDIF
