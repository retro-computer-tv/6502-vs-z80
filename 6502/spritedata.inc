; spritedata.inc: race 3's data, at the same addresses on both machines: the pre-shifted sprite (way c) at $3000
; and $3200, the row tables at $3400-$37FF, the sprite itself (sprite.bin) at $3800.
        org $3000
        include "preshift.inc"
        org $3400
        IF MACHINE == 1
        include "ytab_c64.inc"
        ELSE
        include "ytab_bbc.inc"
        ENDIF
        org $3800
PIC:
        incbin "sprite.bin"
MASK    = PIC+32
