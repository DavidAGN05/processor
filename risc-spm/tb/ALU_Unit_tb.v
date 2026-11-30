`timescale 1ns/1ps
// ============================================================================
// ALU_Unit_tb : checks ADD, SUB, AND, NOT, NOP/invalid opcodes and the zero
//               flag.
//   In Processing_Unit: data_1 = Bus_1 (dest register), data_2 = Reg_Y (src)
//     ADD: data_1 + data_2     SUB: data_1 - data_2
//     AND: data_1 & data_2     NOT: ~data_1
// ============================================================================
module ALU_Unit_tb;

    reg  [3:0] sel;
    reg  [7:0] data_1;
    reg  [7:0] data_2;
    wire [7:0] ALU_out;
    wire       ALU_zero_flag;
    integer    errors;

    ALU_Unit uut (
        .sel(sel),
        .data_1(data_1),
        .data_2(data_2),
        .ALU_zero_flag(ALU_zero_flag),
        .ALU_out(ALU_out)
    );

    task check;
        input [8*20:1] name;
        input [3:0]    t_sel;
        input [7:0]    t_d1;
        input [7:0]    t_d2;
        input [7:0]    exp_out;
        input          exp_z;
        begin
            sel = t_sel; data_1 = t_d1; data_2 = t_d2;
            #10;
            if (ALU_out !== exp_out || ALU_zero_flag !== exp_z) begin
                $display("  FAIL  %-20s d1=%h d2=%h -> out=%h z=%b (expected out=%h z=%b)",
                         name, t_d1, t_d2, ALU_out, ALU_zero_flag, exp_out, exp_z);
                errors = errors + 1;
            end else begin
                $display("  pass  %-20s d1=%h d2=%h -> out=%h z=%b",
                         name, t_d1, t_d2, ALU_out, ALU_zero_flag);
            end
        end
    endtask

    initial begin
        $dumpfile("ALU_Unit_tb.vcd");
        $dumpvars(0, ALU_Unit_tb);
        errors = 0;

        //     name                  sel      d1     d2     out    z
        check("ADD 5+3",             4'b0001, 8'h05, 8'h03, 8'h08, 1'b0);
        check("ADD overflow FF+01",  4'b0001, 8'hFF, 8'h01, 8'h00, 1'b1);
        check("ADD 0+0",             4'b0001, 8'h00, 8'h00, 8'h00, 1'b1);
        check("SUB 9-4",             4'b0010, 8'h09, 8'h04, 8'h05, 1'b0);
        check("SUB 4-4",             4'b0010, 8'h04, 8'h04, 8'h00, 1'b1);
        check("SUB 3-5 (wrap)",      4'b0010, 8'h03, 8'h05, 8'hFE, 1'b0);
        check("AND F0&3C",           4'b0011, 8'hF0, 8'h3C, 8'h30, 1'b0);
        check("AND 0F&F0",           4'b0011, 8'h0F, 8'hF0, 8'h00, 1'b1);
        check("NOT ~0F",             4'b0100, 8'h0F, 8'hAA, 8'hF0, 1'b0); // data_2 ignored
        check("NOT ~FF",             4'b0100, 8'hFF, 8'h00, 8'h00, 1'b1);
        check("NOP",                 4'b0000, 8'h12, 8'h34, 8'h00, 1'b1);
        check("RD opcode (unused)",  4'b0101, 8'h12, 8'h34, 8'h00, 1'b1);
        check("HALT opcode",         4'b1111, 8'h12, 8'h34, 8'h00, 1'b1);

        $display("");
        if (errors == 0) $display("ALU_Unit_tb: ALL TESTS PASSED");
        else             $display("ALU_Unit_tb: %0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
