`timescale 1ns/1ps
// ============================================================================
// RISC_SPM_tb : top-level testbench for the RISC SPM
//   - supplies clock and active-low reset
//   - flushes memory, loads a stored program, runs it until S_halt
//   - probes PC, IR, ALU_out, R0-R3, Reg_Y, Zflag, buses, FSM state and
//     individual memory words (memory arrays are not dumped to VCD, so the
//     wordN probes make them visible in the waveform viewer)
//   - prints an instruction trace and self-checks the final register and
//     memory contents
//
//   Program 1 (textbook): reads memory into registers, SUB decrements a loop
//                         counter, ADD accumulates inside the loop, BRZ
//                         branches to a HALT when the counter reaches 0.
//                         Covers NOP, RD, SUB, ADD, BR, BRZ (taken + not taken), HALT
//   Program 2 (extra)   : covers AND, NOT (incl. zero flag), WR, BRZ taken
// ============================================================================
module RISC_SPM_tb;

    parameter word_size  = 8;
    parameter CLK_PERIOD = 10;           // 100 MHz

    // FSM state codes (must match Control_Unit)
    localparam S_idle = 4'd0,  S_fet1 = 4'd2,  S_fet2 = 4'd3,  S_dec  = 4'd4,
               S_ex1  = 4'd5,  S_rd1  = 4'd6,  S_rd2  = 4'd7,  S_wr1  = 4'd8,
               S_wr2  = 4'd9,  S_br1  = 4'd10, S_br2  = 4'd11, S_halt = 4'd12;

    reg clk;
    reg rst;                             // active low
    integer k;
    integer errors;
    integer cycles;

    // ------------------------------------------------------------------
    // Device under test
    // ------------------------------------------------------------------
    RISC_SPM uut (
        .clk(clk),
        .rst(rst)
    );

    // ------------------------------------------------------------------
    // Clock
    // ------------------------------------------------------------------
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // ------------------------------------------------------------------
    // Probes: processor / controller
    // ------------------------------------------------------------------
    wire [word_size-1:0] PC       = uut.M0_Processor.PC_count;
    wire [word_size-1:0] IR       = uut.M0_Processor.instruction;
    wire [word_size-1:0] ALU_out  = uut.M0_Processor.ALU_out;
    wire [word_size-1:0] R0       = uut.M0_Processor.R0_out;
    wire [word_size-1:0] R1       = uut.M0_Processor.R1_out;
    wire [word_size-1:0] R2       = uut.M0_Processor.R2_out;
    wire [word_size-1:0] R3       = uut.M0_Processor.R3_out;
    wire [word_size-1:0] Reg_Y    = uut.M0_Processor.Reg_Y_out;
    wire                 Zflag    = uut.M0_Processor.Zflag;
    wire [word_size-1:0] Bus_1    = uut.M0_Processor.Bus_1;
    wire [word_size-1:0] Bus_2    = uut.M0_Processor.Bus_2;
    wire [word_size-1:0] Add_R    = uut.address;
    wire [word_size-1:0] mem_word = uut.mem_word;
    wire [3:0]           state    = uut.M1_Controller.state;

    // State name as ASCII (set the waveform radix to ASCII to read it)
    reg [8*6:1] state_name;
    always @(*) begin
        case (state)
            S_idle:  state_name = "idle";
            S_fet1:  state_name = "fet1";
            S_fet2:  state_name = "fet2";
            S_dec:   state_name = "dec";
            S_ex1:   state_name = "ex1";
            S_rd1:   state_name = "rd1";
            S_rd2:   state_name = "rd2";
            S_wr1:   state_name = "wr1";
            S_wr2:   state_name = "wr2";
            S_br1:   state_name = "br1";
            S_br2:   state_name = "br2";
            S_halt:  state_name = "halt";
            default: state_name = "??";
        endcase
    end

    // ------------------------------------------------------------------
    // Probes: memory words
    // ------------------------------------------------------------------
    wire [word_size-1:0] word0,   word1,   word2,   word3,   word4,   word5,   word6;
    wire [word_size-1:0] word7,   word8,   word9,   word10,  word11,  word12,  word13;
    wire [word_size-1:0] word14,  word15,  word20;
    wire [word_size-1:0] word128, word129, word130, word131, word132, word133;
    wire [word_size-1:0] word134, word135, word136, word137, word138, word139;
    wire [word_size-1:0] word140, word255;

    assign word0   = uut.M2_Memory.mem[0];
    assign word1   = uut.M2_Memory.mem[1];
    assign word2   = uut.M2_Memory.mem[2];
    assign word3   = uut.M2_Memory.mem[3];
    assign word4   = uut.M2_Memory.mem[4];
    assign word5   = uut.M2_Memory.mem[5];
    assign word6   = uut.M2_Memory.mem[6];
    assign word7   = uut.M2_Memory.mem[7];
    assign word8   = uut.M2_Memory.mem[8];
    assign word9   = uut.M2_Memory.mem[9];
    assign word10  = uut.M2_Memory.mem[10];
    assign word11  = uut.M2_Memory.mem[11];
    assign word12  = uut.M2_Memory.mem[12];
    assign word13  = uut.M2_Memory.mem[13];
    assign word14  = uut.M2_Memory.mem[14];
    assign word15  = uut.M2_Memory.mem[15];
    assign word20  = uut.M2_Memory.mem[20];

    assign word128 = uut.M2_Memory.mem[128];
    assign word129 = uut.M2_Memory.mem[129];
    assign word130 = uut.M2_Memory.mem[130];
    assign word131 = uut.M2_Memory.mem[131];
    assign word132 = uut.M2_Memory.mem[132];
    assign word133 = uut.M2_Memory.mem[133];
    assign word134 = uut.M2_Memory.mem[134];
    assign word135 = uut.M2_Memory.mem[135];
    assign word136 = uut.M2_Memory.mem[136];
    assign word137 = uut.M2_Memory.mem[137];
    assign word138 = uut.M2_Memory.mem[138];
    assign word139 = uut.M2_Memory.mem[139];
    assign word140 = uut.M2_Memory.mem[140];
    assign word255 = uut.M2_Memory.mem[255];

    // ------------------------------------------------------------------
    // Instruction trace: printed once per instruction, in the decode state
    // (IR is loaded, PC already points past the opcode byte)
    // ------------------------------------------------------------------
    function [8*4:1] mnemonic;
        input [3:0] opcode;
        begin
            case (opcode)
                4'b0000: mnemonic = "NOP";
                4'b0001: mnemonic = "ADD";
                4'b0010: mnemonic = "SUB";
                4'b0011: mnemonic = "AND";
                4'b0100: mnemonic = "NOT";
                4'b0101: mnemonic = "RD";
                4'b0110: mnemonic = "WR";
                4'b0111: mnemonic = "BR";
                4'b1000: mnemonic = "BRZ";
                4'b1111: mnemonic = "HALT";
                default: mnemonic = "ILL";
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (rst && state == S_dec)
            $display("%8t  addr=%3d  IR=%b_%b_%b  %-4s | R0=%h R1=%h R2=%h R3=%h Z=%b",
                     $time, PC - 8'd1, IR[7:4], IR[3:2], IR[1:0], mnemonic(IR[7:4]),
                     R0, R1, R2, R3, Zflag);
    end

    // ------------------------------------------------------------------
    // Tasks
    // ------------------------------------------------------------------
    task flush_memory;
        begin
            for (k = 0; k <= 255; k = k + 1)
                uut.M2_Memory.mem[k] = 8'h00;
        end
    endtask

    // Hold reset low, flush memory, then call the program loader before
    // releasing reset (memory is never written while reset is low).
    task start_reset;
        begin
            rst = 0;
            flush_memory;
        end
    endtask

    task release_reset;
        begin
            repeat (2) @(negedge clk);
            rst = 1;
        end
    endtask

    task run_until_halt;
        input integer max_cycles;
        begin
            cycles = 0;
            while (state !== S_halt && cycles < max_cycles) begin
                @(posedge clk);
                cycles = cycles + 1;
            end
            #1;
            if (state !== S_halt) begin
                $display("FAIL: did not reach S_halt within %0d cycles", max_cycles);
                errors = errors + 1;
            end else begin
                $display("Reached S_halt after %0d cycles", cycles);
            end
        end
    endtask

    task check8;
        input [8*12:1]          name;
        input [word_size-1:0]   actual;
        input [word_size-1:0]   expected;
        begin
            if (actual !== expected) begin
                $display("  FAIL  %-12s = %h (expected %h)", name, actual, expected);
                errors = errors + 1;
            end else begin
                $display("  pass  %-12s = %h", name, actual);
            end
        end
    endtask

    // ------------------------------------------------------------------
    // Program 1 (textbook)
    //   R2 <- 2, R3 <- 0, R1 <- 6 (loop count), R0 <- 1 (decrement)
    //   loop: R1 <- R1 - R0 ; if Z goto HALT ; R3 <- R3 + R2 ; goto loop
    //   result: R1 = 0, R3 = 5 * 2 = 10
    // ------------------------------------------------------------------
    task load_program_1;
        begin
            //                            opcode_src_dest
            uut.M2_Memory.mem[0]   = 8'b0000_00_00;  // NOP
            uut.M2_Memory.mem[1]   = 8'b0101_00_10;  // RD  mem[130] -> R2
            uut.M2_Memory.mem[2]   = 130;
            uut.M2_Memory.mem[3]   = 8'b0101_00_11;  // RD  mem[131] -> R3
            uut.M2_Memory.mem[4]   = 131;
            uut.M2_Memory.mem[5]   = 8'b0101_00_01;  // RD  mem[128] -> R1
            uut.M2_Memory.mem[6]   = 128;
            uut.M2_Memory.mem[7]   = 8'b0101_00_00;  // RD  mem[129] -> R0
            uut.M2_Memory.mem[8]   = 129;

            uut.M2_Memory.mem[9]   = 8'b0010_00_01;  // SUB R1 <- R1 - R0

            uut.M2_Memory.mem[10]  = 8'b1000_00_00;  // BRZ
            uut.M2_Memory.mem[11]  = 134;            //     address holding the BRZ target

            uut.M2_Memory.mem[12]  = 8'b0001_10_11;  // ADD R3 <- R3 + R2
            uut.M2_Memory.mem[13]  = 8'b0111_00_11;  // BR
            uut.M2_Memory.mem[14]  = 140;            //     address holding the BR target

            // Data
            uut.M2_Memory.mem[128] = 6;              // loop count
            uut.M2_Memory.mem[129] = 1;              // decrement
            uut.M2_Memory.mem[130] = 2;              // value added each loop
            uut.M2_Memory.mem[131] = 0;              // accumulator start
            uut.M2_Memory.mem[134] = 139;            // BRZ target
            uut.M2_Memory.mem[139] = 8'b1111_00_00;  // HALT
            uut.M2_Memory.mem[140] = 9;              // BR target: recycle to SUB
        end
    endtask

    // ------------------------------------------------------------------
    // Program 2: AND, NOT, WR, NOT->zero flag, BRZ taken
    //   R0 <- CA, R1 <- A6
    //   R1 <- R1 & R0 = 82 ; R2 <- ~R1 = 7D
    //   mem[130] <- R2 ; mem[131] <- R1
    //   R3 <- FF ; R3 <- ~R3 = 00 (Z = 1) ; BRZ -> mem[133] = 20 -> HALT
    //   address 15 holds a HALT on the wrong (not taken) path, so the final
    //   PC tells which path was taken: 21 = correct, 16 = wrong
    // ------------------------------------------------------------------
    task load_program_2;
        begin
            uut.M2_Memory.mem[0]   = 8'b0101_00_00;  // RD  mem[128] -> R0
            uut.M2_Memory.mem[1]   = 128;
            uut.M2_Memory.mem[2]   = 8'b0101_00_01;  // RD  mem[129] -> R1
            uut.M2_Memory.mem[3]   = 129;
            uut.M2_Memory.mem[4]   = 8'b0011_00_01;  // AND R1 <- R1 & R0
            uut.M2_Memory.mem[5]   = 8'b0100_01_10;  // NOT R2 <- ~R1
            uut.M2_Memory.mem[6]   = 8'b0110_10_00;  // WR  R2 -> mem[130]
            uut.M2_Memory.mem[7]   = 130;
            uut.M2_Memory.mem[8]   = 8'b0110_01_00;  // WR  R1 -> mem[131]
            uut.M2_Memory.mem[9]   = 131;
            uut.M2_Memory.mem[10]  = 8'b0101_00_11;  // RD  mem[132] -> R3
            uut.M2_Memory.mem[11]  = 132;
            uut.M2_Memory.mem[12]  = 8'b0100_11_11;  // NOT R3 <- ~R3 (= 0, sets Z)
            uut.M2_Memory.mem[13]  = 8'b1000_00_00;  // BRZ
            uut.M2_Memory.mem[14]  = 133;            //     address holding the BRZ target
            uut.M2_Memory.mem[15]  = 8'b1111_00_00;  // HALT (wrong path)
            uut.M2_Memory.mem[20]  = 8'b1111_00_00;  // HALT (correct path)

            // Data
            uut.M2_Memory.mem[128] = 8'hCA;
            uut.M2_Memory.mem[129] = 8'hA6;
            uut.M2_Memory.mem[132] = 8'hFF;
            uut.M2_Memory.mem[133] = 20;             // BRZ target
        end
    endtask

    // ------------------------------------------------------------------
    // Main sequence
    // ------------------------------------------------------------------
    initial begin
        $dumpfile("RISC_SPM_tb.vcd");
        $dumpvars(0, RISC_SPM_tb);
        errors = 0;

        // ---------------- Program 1 ----------------
        $display("\n===== Program 1: textbook loop (NOP RD SUB ADD BR BRZ HALT) =====");
        start_reset;
        load_program_1;
        release_reset;
        run_until_halt(500);

        $display("Final state:");
        check8("R0",       R0,      8'd1);
        check8("R1",       R1,      8'd0);
        check8("R2",       R2,      8'd2);
        check8("R3",       R3,      8'd10);
        check8("PC",       PC,      8'd140);   // HALT at 139 fetched, PC incremented
        check8("Zflag",    {7'b0, Zflag}, 8'd1);
        check8("mem[128]", word128, 8'd6);     // data must be unchanged
        check8("mem[131]", word131, 8'd0);

        // ---------------- Program 2 ----------------
        $display("\n===== Program 2: AND NOT WR BRZ(taken) =====");
        start_reset;
        load_program_2;
        release_reset;
        run_until_halt(500);

        $display("Final state:");
        check8("R0",       R0,      8'hCA);
        check8("R1",       R1,      8'h82);    // A6 & CA
        check8("R2",       R2,      8'h7D);    // ~82
        check8("R3",       R3,      8'h00);    // ~FF
        check8("mem[130]", word130, 8'h7D);    // WR R2
        check8("mem[131]", word131, 8'h82);    // WR R1
        check8("PC",       PC,      8'd21);    // HALT at 20 (taken path)
        check8("Zflag",    {7'b0, Zflag}, 8'd1);

        // ---------------- Summary ----------------
        $display("\n==========================================");
        if (errors == 0)
            $display("  ALL TESTS PASSED");
        else
            $display("  %0d TEST(S) FAILED", errors);
        $display("==========================================\n");
        $finish;
    end

    // Safety timeout
    initial begin
        #100000;
        $display("TIMEOUT: simulation did not finish");
        $finish;
    end

endmodule
