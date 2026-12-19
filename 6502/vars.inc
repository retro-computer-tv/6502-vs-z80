; vars.inc: the variables race.inc and the races share, and the results block (RES and what follows).
RES:
STATUS      ds.b 1              ; 0 running, 1 the output checked, $FF it did not
REPSDONE    ds.b 1
CAL         ds.b 4              ; the empty span, in the machine's units (C64 cycles, BBC microseconds)
TOTAL       ds.b 4              ; the job's self-timed spans added up
MIN         ds.b 4
MAX         ds.b 4
OUT         ds.b 16             ; the race's own outputs (checksums, counts)
LIST        ds.b 4*48           ; each run's self-timed span
TRAW        ds.b 4
V           ds.b 4
NUM         ds.b 4
T4          ds.b 4
PZ          ds.b 1
PX          ds.b 1
DIVR        ds.b 1
REM         ds.b 1
PHASE       ds.b 1
CALN        ds.b 1
TMP         ds.b 2
TMP2        ds.b 1
D1          ds.b 2
D2          ds.b 2
ST1         ds.b 2
ST2         ds.b 2
RT1         ds.b 2
RT2         ds.b 2
RH1         ds.b 1
RH2         ds.b 1
RH3         ds.b 1
RH4         ds.b 1
acrsave     ds.b 1
zpsave      ds.b ZPSAVE_LEN
