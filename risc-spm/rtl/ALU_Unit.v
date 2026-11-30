module ALU_Unit (
    input wire [3:0] sel,
    input wire [7:0] data_1,
    input wire [7:0] data_2,
    output wire ALU_zero_flag,
    output reg [7:0] ALU_out
);

    assign ALU_zero_flag = ~|ALU_out; // Set zero flag if ALU_out is zero
    always @(data_1 or data_2 or sel) begin
        case (sel)
            4'b0000: ALU_out = 0; // NOP
            4'b0001: ALU_out = data_1 + data_2; // ADD
            4'b0010: ALU_out = data_1 - data_2; // SUB
            4'b0011: ALU_out = data_1 & data_2; // AND
            4'b0100: ALU_out = ~data_1;    // NOT
            default: ALU_out = 0;
        endcase
    end
endmodule