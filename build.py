"""Builds everything in run/ from the sources.

    python build.py

Needs dasm (2.20.17 or later) for the Commodore 64 and BBC Micro programs, sjasmplus (1.24.0 or later) for the
Spectrum's, c1541 (it comes with VICE) for the Commodore's disk, and tape2wav (from fuse-utils) for the Spectrum's tape
sounds. Each is found on your PATH, or named by an environment variable: DASM, SJASMPLUS, C1541, TAPE2WAV.
"""
from __future__ import annotations

import os
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
RUN = HERE / "run"


def tool(name: str) -> str:
    found = os.environ.get(name.upper()) or shutil.which(name)
    if not found:
        raise SystemExit(f"{name} not found: put it on your PATH or name it in the {name.upper()} environment variable")
    return found


# ---------------------------------------------------------------- the Commodore 64 and the BBC Micro (6502/)

# program: (the machines it is built for, its name on the C64's disk and the BBC's)
PROGRAMS_6502 = {
    "mul_c": (("c64", "bbc"), "MULC"),
    "copy_a": (("c64", "bbc"), "COPYA"),
    "copy_b": (("c64", "bbc"), "COPYB"),
    "copy_c": (("c64", "bbc"), "COPYC"),
    "sum_b": (("c64", "bbc"), "SUMB"),
    "sum_c": (("c64", "bbc"), "SUMC"),
    "sieve_c": (("c64", "bbc"), "SIEVE"),
    "sprite_c": (("c64", "bbc"), "SPRITE"),
    "loop": (("c64", "bbc"), "LOOP"),
    "interrupts": (("bbc",), "INTS"),
    "hwsprite": (("c64",), "HWSPRITE"),
}
MACHINE = {"c64": 1, "bbc": 2}
START = 0x1000                     # every 6502 program starts here: SYS 4096 on the C64, CALL &1000 on the BBC


def assemble_6502(name: str, machine: str, work: Path) -> bytes:
    """The program's memory from START to its last byte (gaps zero)."""
    out = work / f"{name}-{machine}.bin"
    src = HERE / "6502"
    r = subprocess.run([tool("dasm"), str(src / f"{name}.asm"), "-f2", f"-o{out}", f"-I{src}",
                        f"-DMACHINE={MACHINE[machine]}", f"-DP_{name.upper()}=1"], capture_output=True, text=True, cwd=work)
    if r.returncode != 0:
        raise SystemExit(f"dasm failed on {name} ({machine}):\n{r.stdout[-3000:]}{r.stderr}")
    data, i, segments = out.read_bytes(), 0, []
    while i + 4 <= len(data):
        org, length = struct.unpack_from("<HH", data, i)
        segments.append((org, data[i + 4:i + 4 + length]))
        i += 4 + length
    end = max(org + len(b) for org, b in segments)
    image = bytearray(end - START)
    for org, b in segments:
        image[org - START:org - START + len(b)] = b
    return bytes(image)


def c64_prg(image: bytes, sys_line: str) -> bytes:
    """A program file that loads at $0801 with one line of BASIC, 10 SYS 4096, so LOAD and RUN start it."""
    line = struct.pack("<H", 10) + sys_line.encode().replace(b"SYS", b"\x9e") + b"\0"
    basic = struct.pack("<H", 0x0801 + 2 + len(line)) + line + b"\0\0"
    return struct.pack("<H", 0x0801) + basic + bytes(START - 0x0801 - len(basic)) + image


def bbc_mover(pages: int) -> bytes:
    """Run at &3F00: closes the !BOOT file the disc system is reading (*FX119), copies the program from &4000 down to
    &1000 (below where the disc system lets a file load, over its workspace) and starts it. 256 bytes, then the
    program."""
    code = bytes([0xA9, 0x77, 0x20, 0xF4, 0xFF,        # LDA #&77 : JSR OSBYTE
                  0xA2, pages, 0xA0, 0x00,             # LDX #pages : LDY #0
                  0xB9, 0x00, 0x40, 0x99, 0x00, 0x10,  # .loop LDA &4000,Y : STA &1000,Y
                  0xC8, 0xD0, 0xF7,                    # INY : BNE loop
                  0xEE, 0x0B, 0x3F, 0xEE, 0x0E, 0x3F,  # INC loop+2 : INC loop+5 (the next page of each)
                  0xCA, 0xD0, 0xEE,                    # DEX : BNE loop
                  0x4C, 0x00, 0x10])                   # JMP &1000
    return code + bytes(256 - len(code))


def bbc_disc(files: list[tuple[str, bytes, int, int]], title: str, boot: int = 3) -> bytes:
    """An Acorn DFS single-sided 80-track disc (.ssd): files are (name, bytes, load address, exec address)."""
    cat0, cat1, body, sector = bytearray(256), bytearray(256), bytearray(), 2
    t = title.upper().ljust(12)[:12].encode()
    cat0[0:8], cat1[0:4] = t[:8], t[8:12]
    cat1[5] = len(files) * 8
    cat1[6], cat1[7] = (boot << 4) | (800 >> 8), 800 & 0xFF
    placed = []
    for name, data, load, exe in files:
        placed.append((name, data, load, exe, sector))
        body += data + bytes(-len(data) % 256)
        sector += -(-len(data) // 256)
    for i, (name, data, load, exe, start) in enumerate(sorted(placed, key=lambda f: -f[4])):
        o = 8 + i * 8
        cat0[o:o + 8] = name.ljust(7)[:7].encode() + b"$"
        n = len(data)
        cat1[o:o + 8] = bytes([load & 0xFF, load >> 8 & 0xFF, exe & 0xFF, exe >> 8 & 0xFF, n & 0xFF, n >> 8 & 0xFF,
                               (exe >> 16 & 3) << 6 | (n >> 16 & 3) << 4 | (load >> 16 & 3) << 2 | start >> 8 & 3,
                               start & 0xFF])
    return bytes(cat0 + cat1 + body)


def build_6502(work: Path) -> list[str]:
    made, prgs = [], []
    for name, (machines, disk_name) in PROGRAMS_6502.items():
        for machine in machines:
            image = assemble_6502(name, machine, work)
            if machine == "c64":
                path = RUN / f"{name}-c64.prg"
                path.write_bytes(c64_prg(image, "SYS4096:SYS4112" if name == "loop" else "SYS4096"))
                prgs.append((path, disk_name))
            else:
                path = RUN / f"{name}-bbc.ssd"
                pages = -(-len(image) // 256)
                code = bbc_mover(pages) + image
                boot = f"*RUN {disk_name}\r".encode()
                path.write_bytes(bbc_disc([("!BOOT", boot, 0, 0), (disk_name, code, 0x3F00, 0x3F00)], disk_name))
            made.append(path.name)
    disk = RUN / "races-c64.d64"
    disk.unlink(missing_ok=True)
    cmd = [tool("c1541"), "-format", "6502 vs z80,rc", "d64", str(disk)]
    for path, disk_name in prgs:
        cmd += ["-write", str(path), disk_name.lower()]
    subprocess.run(cmd, check=True, capture_output=True)
    return made + [disk.name]


def build_lines() -> str:
    """The BBC Micro's lines in BASIC, on a disc that types the program in and runs it."""
    listing = (HERE / "bbc" / "lines.bas").read_text(encoding="ascii").strip().splitlines()
    boot = ("\r".join(listing) + "\rRUN\r").encode()
    path = RUN / "lines-bbc.ssd"
    path.write_bytes(bbc_disc([("!BOOT", boot, 0, 0)], "LINES"))
    return path.name


# ---------------------------------------------------------------- the ZX Spectrum (spectrum/)

COMMON = {"VAR": 0, "START_T": 4000}
# tape: (program, its words, the settings it is assembled with)
TAPES = {
    "mul_c": ("mul_c", "MUL", {"ORDINARY": 0, "REPS": 1, "HOLD": 12}),
    "mul_c-shared": ("mul_c", "MUL", {"ORDINARY": 1, "REPS": 1, "HOLD": 12, "START_T": 27563}),
    "mul_e": ("mul_e", "MULQ", {"ORDINARY": 0, "REPS": 1, "HOLD": 12}),
    "mul_e-shared": ("mul_e", "MULQ", {"ORDINARY": 1, "REPS": 1, "HOLD": 12, "START_T": 30058}),
    "copy_a": ("copy_a", "COPY_A", {"ORDINARY": 0, "REPS": 100, "HOLD": 37}),
    "copy_b": ("copy_b", "COPY_B", {"ORDINARY": 0, "REPS": 100, "HOLD": 17}),
    "copy_c": ("copy_c", "COPY_C", {"ORDINARY": 0, "REPS": 100, "HOLD": 12}),
    "copy_stack": ("copy_stack", "COPY_STACK", {"ORDINARY": 0, "REPS": 100, "HOLD": 12}),
    "copy_b-screen": ("copy_b", "SCREENCOPY", {"ORDINARY": 1, "REPS": 1, "HOLD": 16, "SCREENCOPY": 1, "FIVE_1": 56947,
                                               "FIVE_2": 67526, "FIVE_3": 3749, "FIVE_4": 8843, "FIVE_5": 15203}),
    "sum_b": ("sum_b", "SUM_B", {"ORDINARY": 0, "REPS": 100, "HOLD": 10}),
    "sum_c": ("sum_c", "SUM_C", {"ORDINARY": 0, "REPS": 100, "HOLD": 9}),
    "sum_c-stripe": ("sum_c", "STRIPE", {"ORDINARY": 1, "STRIPE": 1, "START_T": 56455, "TAPE_T": 7, "PICTURES": 4051}),
    "sieve_c": ("sieve_c", "SIEVE", {"ORDINARY": 0, "REPS": 1, "HOLD": 13}),
    "sprite_c": ("sprite_c", "SPRITE", {"ORDINARY": 0, "REPS": 50, "HOLD": 12, "SPRITE_GRID": 1}),
}


def tap_block(flag: int, data: bytes) -> bytes:
    body = bytes([flag]) + data
    check = 0
    for b in body:
        check ^= b
    return struct.pack("<H", len(body) + 1) + body + bytes([check])


def tap_header(kind: int, name: str, length: int, p1: int, p2: int) -> bytes:
    return bytes([kind]) + name.encode().ljust(10)[:10] + struct.pack("<HHH", length, p1, p2)


def basic_number(n: int) -> bytes:
    return str(n).encode() + bytes([0x0E, 0, 0, n & 0xFF, n >> 8, 0])


def spectrum_tap(race: bytes, race_at: int, runner: bytes, runner_at: int, clear: int, entry: int) -> bytes:
    """10 CLEAR clear: LOAD ""CODE: LOAD ""CODE: RANDOMIZE USR entry, then the two blocks of code."""
    line = (b"\xfd" + basic_number(clear) + b':\xef""\xaf:\xef""\xaf:\xf9\xc0' + basic_number(entry) + b"\r")
    basic = struct.pack(">H", 10) + struct.pack("<H", len(line)) + line
    out = tap_block(0x00, tap_header(0, "race", len(basic), 10, len(basic))) + tap_block(0xFF, basic)
    out += tap_block(0x00, tap_header(3, "racecode", len(race), race_at, 32768)) + tap_block(0xFF, race)
    return out + tap_block(0x00, tap_header(3, "runner", len(runner), runner_at, 32768)) + tap_block(0xFF, runner)


def symbols(path: Path) -> dict[str, int]:
    syms = {}
    for line in path.read_text(encoding="latin-1").splitlines():
        if ": EQU " in line:
            name, value = line.split(": EQU ")
            syms[name.strip()] = int(value.strip(), 16)
    return syms


def build_spectrum(work: Path) -> list[str]:
    made = []
    for tape, (program, words, settings) in TAPES.items():
        out = work / tape
        shutil.copytree(HERE / "spectrum", out)
        defines = {**COMMON, **settings, f"W_{words}": 1}
        r = subprocess.run([tool("sjasmplus"), "--nologo", "--msg=war", "--sym=prog.sym",
                            *[f"-D{k}={v}" for k, v in defines.items()], f"{program}.asm"],
                           cwd=out, capture_output=True, text=True)
        if r.returncode != 0:
            raise SystemExit(f"sjasmplus failed on {tape}:\n{r.stdout[-2000:]}{r.stderr[-2000:]}")
        s = symbols(out / "prog.sym")
        clear = s["RACE_ORG"] - 1 if defines["ORDINARY"] == 1 else 32767
        tap = spectrum_tap((out / "race.bin").read_bytes(), s["RACE_ORG"], (out / "runner.bin").read_bytes(),
                           s["runner_start"], clear, s["entry"])
        path = RUN / f"{tape}-spectrum.tap"
        path.write_bytes(tap)
        wav = path.with_suffix(".wav")
        subprocess.run([tool("tape2wav"), str(path), str(wav)], check=True, capture_output=True)
        made += [path.name, wav.name]
    return made


def main() -> None:
    RUN.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        made = build_6502(Path(tmp)) + [build_lines()] + build_spectrum(Path(tmp))
    for name in made:
        print("run/" + name)


if __name__ == "__main__":
    main()
