module Memory_Unit (
    input wire clk,
    // Control Signals
    input wire write,
    // Data Signals
    input wire [7:0] d_in,
    output wire [7:0] d_out,
    input wire [7:0] address
);

    // Intermediate signals
    reg [7:0] mem [255:0];

    always @(posedge clk) begin
        if (write) begin
            mem[address] <= d_in;
        end
    end

    assign d_out = mem[address];

endmodule
