`include "Register_Unit.v"
`include "D_FF.v"
`include "Program_Counter.v"
`include "Mux_5to1.v"
`include "Mux_3to1.v"
`include "ALU.v"

module Processing_Unit (
    input wire clk,
    input wire rst,
    // Control signals
    input wire Load_R0,
    input wire Load_R1,
    input wire Load_R2,
    input wire Load_R3,
    input wire Load_PC,
    input wire Inc_PC,
    input wire [2:0] Sel_Bus_1_Mux,
    input wire Load_IR,
    input wire Load_Add_Reg,
    input wire Load_Reg_Y,
    input wire Load_Reg_Z,
    input wire [1:0] Sel_Bus_2_Mux,
    // Data signals
    output wire [7:0] instruction,
    output wire Zflag,
    output wire [7:0] Bus_1,
    input wire [7:0] mem_word,
    output wire [7:0] address
);

    // Internal signals
    wire [7:0] R0_out;
    wire [7:0] R1_out;
    wire [7:0] R2_out;
    wire [7:0] R3_out;
    wire [7:0] Reg_Y_out;
    wire [7:0] Bus_2;
    wire [7:0] PC_count;
    wire [7:0] ALU_out;
    wire ALU_zero_flag;
    wire [3:0] opcode = instruction[7:4]; // opcode is the upper 4 bits of the instruction

    // Instantiate Registers
    Register_Unit R0 (
        .clk(clk),
        .rst(rst),
        .enable(Load_R0),
        .d_in(Bus_2),
        .d_out(R0_out)
    );

    Register_Unit R1 (
        .clk(clk),
        .rst(rst),
        .enable(Load_R1),
        .d_in(Bus_2),
        .d_out(R1_out)
    );

    Register_Unit R2 (
        .clk(clk),
        .rst(rst),
        .enable(Load_R2),
        .d_in(Bus_2),
        .d_out(R2_out)
    );

    Register_Unit R3 (
        .clk(clk),
        .rst(rst),
        .enable(Load_R3),
        .d_in(Bus_2),
        .d_out(R3_out)
    );

    Register_Unit Reg_Y (
        .clk(clk),
        .rst(rst),
        .enable(Load_Reg_Y),
        .d_in(Bus_2),
        .d_out(Reg_Y_out)
    );

    Register_Unit IR (
        .clk(clk),
        .rst(rst),
        .enable(Load_IR),
        .d_in(Bus_2),
        .d_out(instruction)
    );

    Register_Unit Add_R (
        .clk(clk),
        .rst(rst),
        .enable(Load_Add_Reg),
        .d_in(Bus_2),
        .d_out(address)
    );

    // Instantiate D Flip-Flop for the Zero Flag Register (Reg_Z)
    D_FF Reg_Z (
        .clk(clk),
        .rst(rst),
        .enable(Load_Reg_Z),
        .d_in(ALU_zero_flag),
        .d_out(Zflag)
    );

    // Instantiate Program Counter
    Program_Counter PC (
        .clk(clk),
        .rst(rst),
        .Load_PC(Load_PC),
        .Inc_PC(Inc_PC),
        .d_in(Bus_2),
        .count(PC_count)
    );

    // Instantiate Multiplexers for Bus_1 and Bus_2
    Mux_5to1 Mux_1 (
        .sel(Sel_Bus_1_Mux),
        .in0(R0_out),
        .in1(R1_out),
        .in2(R2_out),
        .in3(R3_out),
        .in4(PC_count),
        .out(Bus_1)
    );

    Mux_3to1 Mux_2 (
        .sel(Sel_Bus_2_Mux),
        .in0(ALU_out),
        .in1(Bus_1),
        .in2(mem_word), // Default value for unused input
        .out(Bus_2)
    );

    // Instantiate Arithmetic Logic Unit
    ALU ALU (
        .sel(opcode),
        .data_1(Bus_1),
        .data_2(Reg_Y_out),
        .ALU_out(ALU_out),
        .ALU_zero_flag(ALU_zero_flag)
    );

endmodule
