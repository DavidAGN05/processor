`include "Processing_Unit.v"
`include "Control_Unit.v"
`include "Memory_Unit.v"

module RISC_SPM (
    input  wire       clk,
    input  wire       rst,
    output wire [7:0] address,   // memory address
    output wire [7:0] Bus_1,     // data bus (written to memory)
    output wire [7:0] mem_word,  // data read from memory
    output wire       write,       // memory write enable
    output wire       zero,        // ALU zero flag
    output wire [7:0] instruction  // instruction register (IR)
);
    // Control signals
    wire Load_R0;
    wire Load_R1;
    wire Load_R2;
    wire Load_R3;
    wire Load_PC;
    wire Inc_PC;
    wire [2:0] Sel_Bus_1_Mux;
    wire Load_IR;
    wire Load_Add_Reg;
    wire Load_Reg_Y;
    wire Load_Reg_Z;
    wire [1:0] Sel_Bus_2_Mux;

    // Instantiate Processor
    Processing_Unit M0_Processor (
        .clk(clk),
        .rst(rst),
        // Control signals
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
        // Data signals
        .instruction(instruction),
        .Zflag(zero),
        .Bus_1(Bus_1),
        .mem_word(mem_word),
        .address(address)
    );

    // Instantiate Controller
    Control_Unit M1_Controller(
        .clk(clk),
        .rst(rst),
        // Control signals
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
        // Data signals
        .instruction(instruction),
        .zero(zero)
    );

    // Instantiate Memory
    Memory_Unit M2_Memory(
        .clk(clk),
        // Control signals
        .write(write),
        // Data signals
        .d_in(Bus_1),
        .d_out(mem_word),
        .address(address)
    );

endmodule
