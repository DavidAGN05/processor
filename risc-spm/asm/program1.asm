; Computes R3 = 5 * 2 = 10 by repeated addition.
; R1 = loop counter (6), R0 = decrement (1), R2 = value added (2), R3 = accumulator (0)

        ORG   0
        NOP                     ; 0      0000_00_00
        RD    [130], R2         ; 1-2    0101_00_10, 130   R2 <- 2
        RD    [131], R3         ; 3-4    0101_00_11, 131   R3 <- 0
        RD    [128], R1         ; 5-6    0101_00_01, 128   R1 <- 6
        RD    [129], R0         ; 7-8    0101_00_00, 129   R0 <- 1

LOOP:   SUB   R0, R1            ; 9      0010_00_01        R1 <- R1 - R0, sets Z
        BRZ   [134]             ; 10-11  1000_00_00, 134   if Z: PC <- mem[134] = DONE
        ADD   R2, R3            ; 12     0001_10_11        R3 <- R3 + R2
        BR    [140]             ; 13-14  0111_00_11, 140   PC <- mem[140] = LOOP

; ---------------- data ----------------
        ORG   128
COUNT:  DB    6                 ; 128  loop count
DEC:    DB    1                 ; 129  decrement
STEP:   DB    2                 ; 130  value added each loop
ACC:    DB    0                 ; 131  accumulator start

        ORG   134
P_DONE: DB    DONE              ; 134  BRZ pointer -> 139

        ORG   139
DONE:   HALT                    ; 139  1111_00_00
P_LOOP: DB    LOOP              ; 140  BR pointer -> 9


