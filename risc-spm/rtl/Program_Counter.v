module Program_Counter (
    input wire clk,
    input wire rst,
    input wire Load_PC,
    input wire Inc_PC,
    input wire [7:0] d_in,
    output reg [7:0] count
);

    always @(posedge clk or negedge rst) begin
        if (rst == 0) begin
            count <= 0; // Reset the program counter to 0
        end else if (Load_PC) begin
            count <= d_in; // Load the program counter with the input value
        end else if (Inc_PC) begin
            count <= count + 1; // Increment the program counter
        end
    end

endmodule
