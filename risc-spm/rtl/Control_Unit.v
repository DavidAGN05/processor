module Control_Unit (
    input wire clk,
    input wire rst,
    // Control signals
    output reg Load_R0,
    output reg Load_R1,
    output reg Load_R2,
    output reg Load_R3,
    output reg Load_PC,
    output reg Inc_PC,
    output wire [2:0] Sel_Bus_1_Mux,
    output reg Load_IR,
    output reg Load_Add_Reg,
    output reg Load_Reg_Y,
    output reg Load_Reg_Z,
    output wire [1:0] Sel_Bus_2_Mux,
    output reg write,
    // Data signals
    input wire [7:0] instruction,
    input wire zero
);

    // State codes
    parameter   S_idle = 4'd0,
                S_fet1 = 4'd1,
                S_fet2 = 4'd2,
                S_dec = 4'd3,
                S_ex1 = 4'd4,
                S_rd1 = 4'd5,
                S_rd2 = 4'd6,
                S_wr1 = 4'd7,
                S_wr2 = 4'd8,
                S_br1 = 4'd9,
                S_br2 = 4'd10,
                S_halt = 4'd11;

    reg [3:0] state;
    reg [3:0] next_state;

    // internal signals for control logic
    reg sel_ALU;
    reg sel_Bus_1;
    reg sel_Mem;
    reg sel_R0;
    reg sel_R1;
    reg sel_R2;
    reg sel_R3;
    reg sel_PC;
    reg error_flag;

    // Instruction decoding signals
    wire [3:0] opcode = instruction[7:4]; // opcode is upper 4 bits of the instruction
    wire [1:0] source = instruction[3:2]; // source is bits 2 and 3 of the instruction
    wire [1:0] destination = instruction[1:0]; // destination is lower 2 bits of the instruction

    // Multiplexer Select
    assign Sel_Bus_1_Mux[2:0] = sel_R0 ? 0:
                                sel_R1 ? 1:
                                sel_R2 ? 2:
                                sel_R3 ? 3:
                                sel_PC ? 4: 3'bx;

    assign Sel_Bus_2_Mux[1:0] = sel_ALU ? 0:
                                sel_Bus_1 ? 1:
                                sel_Mem ? 2: 2'bx;

    // State transition logic
    always @(posedge clk or negedge rst) begin
        if (rst == 0) begin
            state <= S_idle;
        end else begin
            state <= next_state;
        end
    end

    // Output and Next State Logic
    always @(state or opcode or source or destination or zero) begin
        sel_ALU = 0;
        sel_Bus_1 = 0;
        sel_Mem = 0;
        sel_R0 = 0;
        sel_R1 = 0;
        sel_R2 = 0;
        sel_R3 = 0;
        sel_PC = 0;

        Load_R0 = 0;
        Load_R1 = 0;
        Load_R2 = 0;
        Load_R3 = 0;
        Load_PC = 0;
        Inc_PC = 0;
        Load_IR = 0;
        Load_Add_Reg = 0;
        Load_Reg_Y = 0;
        Load_Reg_Z = 0;
        write = 0;
        error_flag = 0;
        next_state = state;

        case (state)
            S_idle: begin
                next_state = S_fet1;
            end

            S_fet1: begin
                Load_Add_Reg = 1;
                sel_PC = 1;
                sel_Bus_1 = 1;
                next_state = S_fet2;
            end

            S_fet2: begin
                Load_IR = 1;
                Inc_PC = 1;
                sel_Mem = 1;
                next_state = S_dec;
            end

            S_dec: begin
                case (opcode)
                    // Single-Byte Instructions
                    4'b0000: // NOP
                        next_state = S_fet1;
                    4'b0001, // ADD
                    4'b0010, // SUB
                    4'b0011: // AND
                    begin
                        case (source)
                            2'b00: sel_R0 = 1;
                            2'b01: sel_R1 = 1;
                            2'b10: sel_R2 = 1;
                            2'b11: sel_R3 = 1;
                            default: error_flag = 1;
                        endcase
                        Load_Reg_Y = 1;
                        sel_Bus_1 = 1;
                        next_state = S_ex1;
                    end
                    4'b0100: // NOT
                    begin
                        case (source)
                            2'b00: sel_R0 = 1;
                            2'b01: sel_R1 = 1;
                            2'b10: sel_R2 = 1;
                            2'b11: sel_R3 = 1;
                            default: error_flag = 1;
                        endcase
                        case (destination)
                            2'b00: Load_R0 = 1;
                            2'b01: Load_R1 = 1;
                            2'b10: Load_R2 = 1;
                            2'b11: Load_R3 = 1;
                            default: error_flag = 1;
                        endcase
                        Load_Reg_Z = 1;
                        sel_Bus_1 = 1;
                        sel_ALU = 1;
                        next_state = S_fet1;
                    end
                    // Two Byte Instructions
                    4'b0101: // RD
                    begin
                        Load_Add_Reg = 1;
                        sel_PC = 1;
                        sel_Bus_1 = 1;
                        next_state = S_rd1;
                    end
                    4'b0110: // WR
                    begin
                        Load_Add_Reg = 1;
                        sel_PC = 1;
                        sel_Bus_1 = 1;
                        next_state = S_wr1;
                    end
                    4'b0111: // BR
                    begin
                        Load_Add_Reg = 1;
                        sel_PC = 1;
                        sel_Bus_1 = 1;
                        next_state = S_br1;
                    end
                    4'b1000: // BRZ
                    begin
                        if (zero == 1) begin
                            Load_Add_Reg = 1;
                            sel_PC = 1;
                            sel_Bus_1 = 1;
                            next_state = S_br1;
                        end
                        else begin
                            Inc_PC = 1;
                            next_state = S_fet1;
                        end
                    end
                    default: next_state = S_halt;
                endcase
            end

            S_ex1: begin
                case (destination)
                    2'b00: begin
                        Load_R0 = 1;
                        sel_R0 = 1;
                    end
                    2'b01: begin
                        Load_R1 = 1;
                        sel_R1 = 1;
                    end
                    2'b10: begin
                        Load_R2 = 1;
                        sel_R2 = 1;
                    end
                    2'b11: begin
                        Load_R3 = 1;
                        sel_R3 = 1;
                    end
                    default: error_flag = 1;
                endcase
                Load_Reg_Z = 1;
                sel_ALU = 1;
                next_state = S_fet1;
            end
        
            S_rd1: begin
                Load_Add_Reg = 1;
                Inc_PC = 1;
                sel_Mem = 1;
                next_state = S_rd2;
            end

            S_rd2: begin
                case (destination)
                    2'b00: Load_R0 = 1;
                    2'b01: Load_R1 = 1;
                    2'b10: Load_R2 = 1;
                    2'b11: Load_R3 = 1;
                    default: error_flag = 1;
                endcase
                sel_Mem = 1;
                next_state = S_fet1;
            end

            S_wr1: begin
                Load_Add_Reg = 1;
                Inc_PC = 1;
                sel_Mem = 1;
                next_state = S_wr2;
            end

            S_wr2: begin
                case (source)
                    2'b00: sel_R0 = 1;
                    2'b01: sel_R1 = 1;
                    2'b10: sel_R2 = 1;
                    2'b11: sel_R3 = 1;
                    default: error_flag = 1;
                endcase
                write = 1;
                next_state = S_fet1;
            end

            S_br1: begin
                Load_Add_Reg = 1;
                sel_Mem = 1;
                next_state = S_br2;
            end

            S_br2: begin
                Load_PC = 1;
                sel_Mem = 1;
                next_state = S_fet1;
            end

            S_halt: begin
                next_state = S_halt;
            end

            default: begin
                next_state = S_idle;
            end
        endcase
    end
endmodule
