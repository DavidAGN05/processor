`timescale 1ns/1ps
// ============================================================================
// Control_Unit_tb : steps the FSM through every instruction and checks the
//                   state sequence and the control outputs in each state.
//   The instruction is held constant (stands in for the IR), so each test is
//   reset -> idle -> fet1 -> fet2 -> dec -> (execute states) -> fet1/halt.
// ============================================================================
module Control_Unit_tb;

    parameter CLK_PERIOD = 10;

    localparam S_idle = 4'd0,  S_fet1 = 4'd2,  S_fet2 = 4'd3,  S_dec  = 4'd4,
               S_ex1  = 4'd5,  S_rd1  = 4'd6,  S_rd2  = 4'd7,  S_wr1  = 4'd8,
               S_wr2  = 4'd9,  S_br1  = 4'd10, S_br2  = 4'd11, S_halt = 4'd12;

    // Control vector bit positions:
    // {Load_R0, Load_R1, Load_R2, Load_R3, Load_PC, Inc_PC,
    //  Load_IR, Load_Add_Reg, Load_Reg_Y, Load_Reg_Z, write}
    localparam [10:0] NONE   = 11'b0,
                      L_R0   = 11'b1 << 10,
                      L_R1   = 11'b1 << 9,
                      L_R2   = 11'b1 << 8,
                      L_R3   = 11'b1 << 7,
                      L_PC   = 11'b1 << 6,
                      INC_PC = 11'b1 << 5,
                      L_IR   = 11'b1 << 4,
                      L_ADD  = 11'b1 << 3,
                      L_Y    = 11'b1 << 2,
                      L_Z    = 11'b1 << 1,
                      WRITE  = 11'b1 << 0;

    // Bus select encodings (X = don't care)
    localparam [2:0] B1_R0 = 3'd0, B1_R1 = 3'd1, B1_R2 = 3'd2, B1_R3 = 3'd3,
                     B1_PC = 3'd4, B1_X  = 3'bxxx;
    localparam [1:0] B2_ALU = 2'd0, B2_BUS1 = 2'd1, B2_MEM = 2'd2, B2_X = 2'bxx;

    reg        clk;
    reg        rst;
    reg  [7:0] instruction;
    reg        zero;

    wire Load_R0, Load_R1, Load_R2, Load_R3, Load_PC, Inc_PC;
    wire Load_IR, Load_Add_Reg, Load_Reg_Y, Load_Reg_Z, write;
    wire [2:0] Sel_Bus_1_Mux;
    wire [1:0] Sel_Bus_2_Mux;

    integer errors;
    integer checks;

    Control_Unit uut (
        .clk(clk),
        .rst(rst),
        .Load_R0(Load_R0),
        .Load_R1(Load_R1),
        .Load_R2(Load_R2),
        .Load_R3(Load_R3),
        .Load_PC(Load_PC),
        .Inc_PC(Inc_PC),
        .Sel_Bus_1_Mux(Sel_Bus_1_Mux),
        .Load_IR(Load_IR),
        .Load_Add_Reg(Load_Add_Reg),
        .Load_Reg_Y(Load_Reg_Y),
        .Load_Reg_Z(Load_Reg_Z),
        .Sel_Bus_2_Mux(Sel_Bus_2_Mux),
        .write(write),
        .instruction(instruction),
        .zero(zero)
    );

    wire [3:0]  state = uut.state;
    wire [10:0] ctrl  = {Load_R0, Load_R1, Load_R2, Load_R3, Load_PC, Inc_PC,
                         Load_IR, Load_Add_Reg, Load_Reg_Y, Load_Reg_Z, write};

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Check the current state and its outputs
    task check_state;
        input [3:0]  exp_state;
        input [10:0] exp_ctrl;
        input [2:0]  exp_sel1;
        input [1:0]  exp_sel2;
        begin
            checks = checks + 1;
            if (state !== exp_state ||
                ctrl  !== exp_ctrl  ||
                (exp_sel1 !== B1_X && Sel_Bus_1_Mux !== exp_sel1) ||
                (exp_sel2 !== B2_X && Sel_Bus_2_Mux !== exp_sel2)) begin
                $display("  FAIL  state=%0d ctrl=%b sel1=%b sel2=%b | expected state=%0d ctrl=%b sel1=%b sel2=%b",
                         state, ctrl, Sel_Bus_1_Mux, Sel_Bus_2_Mux,
                         exp_state, exp_ctrl, exp_sel1, exp_sel2);
                errors = errors + 1;
            end
        end
    endtask

    // Advance one clock, then let the combinational outputs settle
    task step;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    // Reset with a new instruction, then walk idle -> fet1 -> fet2 -> dec
    task start;
        input [8*24:1] name;
        input [7:0]    instr;
        input          z;
        begin
            $display("%-24s (IR=%b_%b_%b, zero=%b)", name,
                     instr[7:4], instr[3:2], instr[1:0], z);
            @(negedge clk);
            rst = 0; instruction = instr; zero = z;
            #1;
            check_state(S_idle, NONE, B1_X, B2_X);
            @(negedge clk);
            rst = 1;
            step; check_state(S_fet1, L_ADD,        B1_PC, B2_BUS1);
            step; check_state(S_fet2, L_IR | INC_PC, B1_X,  B2_MEM);
            step;   // now in S_dec: caller checks it
        end
    endtask

    initial begin
        $dumpfile("Control_Unit_tb.vcd");
        $dumpvars(0, Control_Unit_tb);
        errors = 0; checks = 0;
        rst = 0; instruction = 0; zero = 0;

        // NOP: dec -> fet1
        start("NOP", 8'b0000_00_00, 0);
        check_state(S_dec,  NONE,  B1_X, B2_X);
        step; check_state(S_fet1, L_ADD, B1_PC, B2_BUS1);

        // ADD R1 <- R1 + R2: dec loads Reg_Y with src, ex1 writes dest
        start("ADD src=R2 dest=R1", 8'b0001_10_01, 0);
        check_state(S_dec,  L_Y,         B1_R2, B2_BUS1);
        step; check_state(S_ex1,  L_R1 | L_Z, B1_R1, B2_ALU);
        step; check_state(S_fet1, L_ADD,      B1_PC, B2_BUS1);

        // SUB R3 <- R3 - R0
        start("SUB src=R0 dest=R3", 8'b0010_00_11, 0);
        check_state(S_dec,  L_Y,         B1_R0, B2_BUS1);
        step; check_state(S_ex1,  L_R3 | L_Z, B1_R3, B2_ALU);
        step; check_state(S_fet1, L_ADD,      B1_PC, B2_BUS1);

        // AND R0 <- R0 & R3
        start("AND src=R3 dest=R0", 8'b0011_11_00, 0);
        check_state(S_dec,  L_Y,         B1_R3, B2_BUS1);
        step; check_state(S_ex1,  L_R0 | L_Z, B1_R0, B2_ALU);
        step; check_state(S_fet1, L_ADD,      B1_PC, B2_BUS1);

        // NOT R2 <- ~R1: done in dec, single cycle
        start("NOT src=R1 dest=R2", 8'b0100_01_10, 0);
        check_state(S_dec,  L_R2 | L_Z,  B1_R1, B2_ALU);
        step; check_state(S_fet1, L_ADD,      B1_PC, B2_BUS1);

        // RD R3 <- mem[second byte]
        start("RD dest=R3", 8'b0101_00_11, 0);
        check_state(S_dec,  L_ADD,          B1_PC, B2_BUS1);  // Add_R <- PC
        step; check_state(S_rd1,  L_ADD | INC_PC, B1_X,  B2_MEM);   // Add_R <- second byte
        step; check_state(S_rd2,  L_R3,           B1_X,  B2_MEM);   // R3 <- mem[Add_R]
        step; check_state(S_fet1, L_ADD,          B1_PC, B2_BUS1);

        // WR mem[second byte] <- R2
        start("WR src=R2", 8'b0110_10_00, 0);
        check_state(S_dec,  L_ADD,          B1_PC, B2_BUS1);
        step; check_state(S_wr1,  L_ADD | INC_PC, B1_X,  B2_MEM);
        step; check_state(S_wr2,  WRITE,          B1_R2, B2_X);     // Bus_1 = R2 -> memory
        step; check_state(S_fet1, L_ADD,          B1_PC, B2_BUS1);

        // BR: PC <- mem[second byte]
        start("BR", 8'b0111_00_00, 0);
        check_state(S_dec,  L_ADD,  B1_PC, B2_BUS1);
        step; check_state(S_br1,  L_ADD,  B1_X,  B2_MEM);
        step; check_state(S_br2,  L_PC,   B1_X,  B2_MEM);
        step; check_state(S_fet1, L_ADD,  B1_PC, B2_BUS1);

        // BRZ with zero = 1: behaves like BR
        start("BRZ taken", 8'b1000_00_00, 1);
        check_state(S_dec,  L_ADD,  B1_PC, B2_BUS1);
        step; check_state(S_br1,  L_ADD,  B1_X,  B2_MEM);
        step; check_state(S_br2,  L_PC,   B1_X,  B2_MEM);
        step; check_state(S_fet1, L_ADD,  B1_PC, B2_BUS1);

        // BRZ with zero = 0: skip the address byte and fetch next
        start("BRZ not taken", 8'b1000_00_00, 0);
        check_state(S_dec,  INC_PC, B1_X,  B2_X);
        step; check_state(S_fet1, L_ADD,  B1_PC, B2_BUS1);

        // HALT: stays in S_halt until reset
        start("HALT", 8'b1111_00_00, 0);
        check_state(S_dec,  NONE, B1_X, B2_X);
        step; check_state(S_halt, NONE, B1_X, B2_X);
        step; check_state(S_halt, NONE, B1_X, B2_X);
        step; check_state(S_halt, NONE, B1_X, B2_X);

        // Unused opcode: also halts
        start("Illegal opcode 1001", 8'b1001_00_00, 0);
        check_state(S_dec,  NONE, B1_X, B2_X);
        step; check_state(S_halt, NONE, B1_X, B2_X);

        // Reset leaves S_halt
        $display("Reset from halt");
        @(negedge clk); rst = 0; #1;
        check_state(S_idle, NONE, B1_X, B2_X);
        @(negedge clk); rst = 1;
        step; check_state(S_fet1, L_ADD, B1_PC, B2_BUS1);

        $display("");
        if (errors == 0) $display("Control_Unit_tb: ALL %0d CHECKS PASSED", checks);
        else             $display("Control_Unit_tb: %0d of %0d CHECKS FAILED", errors, checks);
        $finish;
    end

endmodule
