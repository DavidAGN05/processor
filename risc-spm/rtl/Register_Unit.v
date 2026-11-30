module Register_Unit (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire [7:0] d_in,
    output reg [7:0] d_out
);

    always @(posedge clk or negedge rst) begin
        if (rst == 0) begin
            d_out <= 0;
        end else if (enable) begin
            d_out <= d_in;
        end
    end

endmodule
