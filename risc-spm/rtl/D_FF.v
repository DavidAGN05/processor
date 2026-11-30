module D_FF (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire d_in,
    output reg d_out
);

    always @(posedge clk or negedge rst) begin
        if (rst == 0) begin
            d_out <= 0;
        end else if (enable) begin
            d_out <= d_in;
        end
    end

endmodule
