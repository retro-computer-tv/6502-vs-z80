; copydefs.asm: race 1 (copy 6,144 bytes) for the Spectrum, the memory map and everything but the job.
; Clean: code at 0x8000, the source at 0xB800, the destination at 0xD000 (all uncontended).
; Ordinary: code at 0x5E00, the source at 0x6000, the destination the display file at 0x4000 (all contended: a
; routine loaded by BASIC below 0x8000, copying a picture to the screen).
; Screen (ORDINARY=2): code and source clean, the destination the display file:
; a game's back buffer in high memory copied to the screen.
    IF ORDINARY == 1
RACE_ORG    EQU 0x5E00
SRC         EQU 0x6000
DST         EQU 0x4000
    ELSEIF ORDINARY == 2
RACE_ORG    EQU 0x8000
SRC         EQU 0xB800
DST         EQU 0x4000
    ELSE
RACE_ORG    EQU 0x8000
SRC         EQU 0xB800
DST         EQU 0xD000
    ENDIF
LEN         EQU 6144
