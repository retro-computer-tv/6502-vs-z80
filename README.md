# 6502 vs Z80: the races

The races from Retro Computer TV's film [6502 vs Z80: Was 1 MHz Really Slower Than 3.5 MHz?](https://www.youtube.com/watch?v=iKKbcJwrTD4): the same jobs on a ZX Spectrum, a Commodore 64 and a BBC Micro, ready to load into the machines or an emulator. On the Commodore and the BBC Micro each race times itself with the machine's own clock and prints the count.

| Program | What it does | Machines | In the film |
|---|---|---|---|
| mul_c | Multiplies every pair of numbers from 0 x 0 to 255 x 255, 65,536 multiplications, from a table of quarter squares. On the Spectrum it's the program from the first race; on the Commodore and the BBC Micro it's the quicker one. | Spectrum, C64, BBC Micro | Is 3.5 MHz really three and a half times faster?, So who won? |
| mul_c, shared | The Spectrum's multiplications with all of the program in the 16K the Spectrum shares with its screen, where the ULA holds the processor up while it draws. | Spectrum | What happens when the Commodore's screen comes back on? |
| mul_e | The Spectrum's quicker program, in its own memory and in the shared 16K. | Spectrum | So who won? |
| copy_a | Copies 6,144 bytes, a Spectrum screenful, one byte at a time, 100 times over. | all three | What would it take for a Spectrum to beat a BBC Micro? |
| copy_b | The same copy the usual way: LDIR on the Spectrum, an indexed loop one page after another on the 6502. | all three | The same chapter |
| copy_c | The quickest way that fits: 24 LDIs a pass on the Spectrum, all 24 pages side by side on the 6502. | all three | The same chapter |
| copy_stack | The Spectrum's stack copy: POP sixteen bytes into its registers and PUSH them out again. | Spectrum | The same chapter |
| copy_b, screen | LDIR copying our picture of a Z80A onto the Spectrum's screen five times, each starting at a different point in the frame, with all of it in the shared 16K. | Spectrum | Why does the same program take a different time every time? |
| sum_b | Adds 1,024 sixteen-bit numbers into one total, one after another, 100 times over. | all three | What would it take for a Spectrum to beat a BBC Micro? |
| sum_c | The same sum the quick way: POP and ADD on the Spectrum, low halves then high halves on the 6502. | all three | The same chapter |
| sum_c, stripe | The Spectrum's stack sum once every picture with all of it in the shared 16K, the border yellow while it runs. For a minute each sum starts at the same place in the picture, then a line of the television later every five pictures, and the yellow band grows as the sum meets more of the screen's drawing. | Spectrum | Why does the same program take a different time every time? |
| loop | One long loop that only counts, timed. On the Commodore it runs with the screen off, then on. | C64, BBC Micro | What happens when the Commodore's screen comes back on?, Why doesn't the BBC pay for its screen? |
| interrupts | The same loop with the BBC Micro's interrupts on, and how many of its ticks went on them. | BBC Micro | Why doesn't the BBC pay for its screen? |
| hwsprite | The Commodore's hardware sprite gliding over the screen, moved fifty times a second, with what each move costs. | C64 | The same chapter |
| sprite_c | Draws a 16 by 16 sprite with a mask, 5,000 times, at 100 places on the screen. | all three | The same chapter |
| lines | Six lines of BBC BASIC drawing straight lines at random in MODE 0. | BBC Micro | The same chapter |
| sieve_c | BYTE's sieve of Eratosthenes in machine code: 8,191 flags, ten times over, 1,899 primes. | all three | So why did the Spectrum lose in the magazines? |

The Commodore's and the BBC Micro's program in the first multiplication race is Charles H. Putney's "ultra-fast 8 x 8 multiply" from Apple Assembly Line (March 1986), and the sieve in BASIC is Jim Gilbreath's from BYTE (September 1981). Neither is ours, so neither is here.

## Run them

Nothing to build: everything ready to run is in the [run](run) folder. A program that doesn't go back to BASIC stays on its result: reset the machine to run another.

### Commodore 64

Every Commodore program is on one disk, [races-c64.d64](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/races-c64.d64). Open it in an emulator such as [VICE](https://vice-emu.sourceforge.io/) (or drop it on the window), or use it on a real C64 through an SD2IEC, a 1541 Ultimate or a Pi1541, or written to a floppy. Each program is also in run/ as its own `.prg`.

| Program | Load and run |
|---|---|
| mul_c | `LOAD "MULC",8` then `RUN` |
| copy_a, copy_b, copy_c | `LOAD "COPYA",8` then `RUN` (and `COPYB`, `COPYC`) |
| sum_b, sum_c | `LOAD "SUMB",8` then `RUN` (and `SUMC`) |
| sieve_c | `LOAD "SIEVE",8` then `RUN` |
| sprite_c | `LOAD "SPRITE",8` then `RUN` |
| loop | `LOAD "LOOP",8` then `RUN`: the loop with the screen off, then on, then back to BASIC |
| hwsprite | `LOAD "HWSPRITE",8` then `RUN` |

The screen goes blank while a race runs, because the Commodore's video chip takes cycles from the processor to draw it. To race with the screen on, load a race as above and type `SYS 4112` instead of `RUN`. They are written for a PAL Commodore 64.

### BBC Micro

Each program is its own disc, and starts itself: hold SHIFT and press BREAK. They need a Model B with a disc system (Acorn's DFS or one that works like it), in an emulator such as [b2](https://github.com/tom-seddon/b2) or [BeebEm](http://www.mkw.me.uk/beebem/), or on a real machine from a floppy, a Gotek or an SD card system.

| Program | Disc |
|---|---|
| mul_c | [mul_c-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_c-bbc.ssd) |
| copy_a, copy_b, copy_c | [copy_a-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_a-bbc.ssd), [copy_b-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_b-bbc.ssd), [copy_c-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_c-bbc.ssd) |
| sum_b, sum_c | [sum_b-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_b-bbc.ssd), [sum_c-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_c-bbc.ssd) |
| sieve_c | [sieve_c-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sieve_c-bbc.ssd) |
| sprite_c | [sprite_c-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sprite_c-bbc.ssd) |
| loop | [loop-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/loop-bbc.ssd) |
| interrupts | [interrupts-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/interrupts-bbc.ssd) |
| lines | [lines-bbc.ssd](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/lines-bbc.ssd) |

The loop and the interrupts go back to BASIC when they've finished, so you can run them again with `CALL &1000`. Type `MODE 0` first and the loop takes exactly as long in the BBC's biggest picture. To see what the analogue port's interrupts cost, press BREAK on its own, type `*FX16,0` (it stops them) and then `*RUN INTS`: fewer of the ticks go on interrupts. Each run of the interrupts gives a slightly different count, because it depends on where the interrupts fall.

The lines, if you'd rather type them in:

```
10 MODE 0
20 VDU 23,1,0;0;0;0;
30 REPEAT
40 MOVE RND(1280)-1,RND(1024)-1
50 DRAW RND(1280)-1,RND(1024)-1
60 UNTIL FALSE
```

Line 20 turns the cursor off. Press ESCAPE to stop.

### ZX Spectrum

Each program is a tape, and a sound file of the same tape:

| Program | Tape file | Tape sound |
|---|---|---|
| mul_c | [mul_c-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_c-spectrum.tap) | [mul_c-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_c-spectrum.wav) |
| mul_c, shared | [mul_c-shared-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_c-shared-spectrum.tap) | [mul_c-shared-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_c-shared-spectrum.wav) |
| mul_e | [mul_e-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_e-spectrum.tap) | [mul_e-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_e-spectrum.wav) |
| mul_e, shared | [mul_e-shared-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_e-shared-spectrum.tap) | [mul_e-shared-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/mul_e-shared-spectrum.wav) |
| copy_a | [copy_a-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_a-spectrum.tap) | [copy_a-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_a-spectrum.wav) |
| copy_b | [copy_b-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_b-spectrum.tap) | [copy_b-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_b-spectrum.wav) |
| copy_c | [copy_c-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_c-spectrum.tap) | [copy_c-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_c-spectrum.wav) |
| copy_stack | [copy_stack-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_stack-spectrum.tap) | [copy_stack-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_stack-spectrum.wav) |
| copy_b, screen | [copy_b-screen-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_b-screen-spectrum.tap) | [copy_b-screen-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/copy_b-screen-spectrum.wav) |
| sum_b | [sum_b-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_b-spectrum.tap) | [sum_b-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_b-spectrum.wav) |
| sum_c | [sum_c-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_c-spectrum.tap) | [sum_c-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_c-spectrum.wav) |
| sum_c, stripe | [sum_c-stripe-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_c-stripe-spectrum.tap) | [sum_c-stripe-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sum_c-stripe-spectrum.wav) |
| sieve_c | [sieve_c-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sieve_c-spectrum.tap) | [sieve_c-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sieve_c-spectrum.wav) |
| sprite_c | [sprite_c-spectrum.tap](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sprite_c-spectrum.tap) | [sprite_c-spectrum.wav](https://github.com/retro-computer-tv/6502-vs-z80/raw/main/run/sprite_c-spectrum.wav) |

**In an emulator.** Set [Fuse](https://fuse-emulator.sourceforge.net/) or any Spectrum emulator to a 48K Spectrum and open the `.tap` file. It loads with `LOAD ""` and starts by itself.

**On a real Spectrum, from the sound file.** Connect a phone or PC's headphone socket to the Spectrum's EAR socket, type `LOAD ""` and play the `.wav` at high volume, as you would a cassette. A tape or SD interface (a TZXDuino, a divMMC and so on) takes the `.tap` file instead.

The Spectrum's programs print that they've finished and what they worked out, but never a time. The Spectrum's own clock counts the interrupts that come fifty times a second, and the races run with interrupts off, so it can't time them. Time them yourself, from GO to the beep. In the shared 16K a race's time also depends on where in the television picture it starts, so each program starts at the same place every time.

## What the counts mean

The Commodore and the BBC Micro print a count of clock ticks, read from a timer chip, and the seconds it comes to. The BBC Micro's processor runs at 2,000,000 ticks a second and the Commodore's (a PAL one) at 985,248. The count is for one job: the copies and the sums run 100 times and the sprite 5,000 times, and the count is the whole run divided by that number. Reading the timer takes a few ticks of its own, so each program first times an empty job and takes that off.

With the Commodore's screen on, or the BBC's interrupts on, a count changes a little from one run to the next, because it depends on where in the picture the job starts or where the interrupts fall. Everything else gives the same count every time.

## Building

Only needed to change a program. The 6502 programs, one source for both machines, are in [6502](6502), for [dasm](https://github.com/dasm-assembler/dasm/releases) 2.20.17 or later; the Spectrum's are in [spectrum](spectrum), for [sjasmplus](https://github.com/z00m128/sjasmplus/releases) 1.24.0 or later (download the ready-made release of each for your system). The Commodore's disk is made with `c1541`, which comes with VICE, and the Spectrum's tape sounds with `tape2wav`, from [fuse-utils](https://fuse-emulator.sourceforge.net/fuse-utils.php). With them on your PATH, or named by the environment variables `DASM`, `SJASMPLUS`, `C1541` and `TAPE2WAV`:

```
python build.py
```

writes everything in run/. What each program prints is in `6502/words.inc` and `spectrum/words.asm`.

## Licence

MIT: see [LICENSE](LICENSE). The programs are ours; no ROMs are included, and an emulator brings its own.
