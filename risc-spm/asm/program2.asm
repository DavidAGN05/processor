; R1 = CA & A6 = 82, R2 = ~R1 = 7D, store both,
; then R3 = ~FF = 00 sets Z, so BRZ must jump to the HALT at 20.

        ORG   0
        RD    [128], R0         ; 0-1    0101_00_00, 128   R0 <- CA
        RD    [129], R1         ; 2-3    0101_00_01, 129   R1 <- A6
        AND   R0, R1            ; 4      0011_00_01        R1 <- R1 & R0 = 82
        NOT   R1, R2            ; 5      0100_01_10        R2 <- ~R1 = 7D
        WR    R2, [130]         ; 6-7    0110_10_00, 130   mem[130] <- R2
        WR    R1, [131]         ; 8-9    0110_01_00, 131   mem[131] <- R1
        RD    [132], R3         ; 10-11  0101_00_11, 132   R3 <- FF
        NOT   R3, R3            ; 12     0100_11_11        R3 <- ~R3 = 00, Z = 1
        BRZ   [133]             ; 13-14  1000_00_00, 133   PC <- mem[133] = DONE
        HALT                    ; 15     1111_00_00        wrong path (not taken)

        ORG   20
DONE:   HALT                    ; 20     1111_00_00        correct path

; ---------------- data ----------------
        ORG   128
A:      DB    0xCA              ; 128
B:      DB    0xA6              ; 129
OUT1:   DB    ?                 ; 130  <- R2 (7D)
OUT2:   DB    ?                 ; 131  <- R1 (82)
ALL1:   DB    0xFF              ; 132
P_DONE: DB    DONE              ; 133  BRZ pointer -> 20


