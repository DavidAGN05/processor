`timescale 1ns/1ps
// ============================================================================
// Memory_Unit_tb : checks synchronous write, asynchronous (combinational)
//                  read, and that nothing is written when write = 0.
// ============================================================================
module Memory_Unit_tb;

    parameter CLK_PERIOD = 10;

    reg        clk;
    reg        write;
    reg  [7:0] d_in;
    reg  [7:0] address;
    wire [7:0] d_out;
    integer    errors;
    integer    k;

    Memory_Unit uut (
        .clk(clk),
        .write(write),
        .d_in(d_in),
        .d_out(d_out),
        .address(address)
    );

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Write one word: inputs change on the falling edge, captured on the rising edge
    task mem_write;
        input [7:0] addr;
        input [7:0] data;
        begin
            @(negedge clk);
            address = addr; d_in = data; write = 1;
            @(negedge clk);
            write = 0;
        end
    endtask

    // Read is combinational: no clock edge needed
    task mem_check;
        input [7:0] addr;
        input [7:0] expected;
        begin
            address = addr;
            #1;
            if (d_out !== expected) begin
                $display("  FAIL  mem[%3d] = %h (expected %h)", addr, d_out, expected);
                errors = errors + 1;
            end else begin
                $display("  pass  mem[%3d] = %h", addr, d_out);
            end
        end
    endtask

    initial begin
        $dumpfile("Memory_Unit_tb.vcd");
        $dumpvars(0, Memory_Unit_tb);
        errors = 0;
        write = 0; d_in = 0; address = 0;

        // Write to the first, last and some middle addresses
        $display("Write then read back:");
        mem_write(8'd0,   8'hA5);
        mem_write(8'd1,   8'h5A);
        mem_write(8'd128, 8'h77);
        mem_write(8'd255, 8'h3C);
        mem_check(8'd0,   8'hA5);
        mem_check(8'd1,   8'h5A);
        mem_check(8'd128, 8'h77);
        mem_check(8'd255, 8'h3C);

        // write = 0 must not change memory, even across clock edges
        $display("Hold (write = 0):");
        @(negedge clk);
        address = 8'd0; d_in = 8'hFF; write = 0;
        repeat (3) @(posedge clk);
        mem_check(8'd0, 8'hA5);

        // Overwrite an existing word
        $display("Overwrite:");
        mem_write(8'd128, 8'h11);
        mem_check(8'd128, 8'h11);

        // Write a pattern to every address and read it all back
        $display("Full sweep (256 words):");
        for (k = 0; k < 256; k = k + 1)
            mem_write(k[7:0], ~k[7:0]);
        begin : sweep
            integer bad;
            bad = 0;
            for (k = 0; k < 256; k = k + 1) begin
                address = k[7:0];
                #1;
                if (d_out !== ~k[7:0]) bad = bad + 1;
            end
            if (bad != 0) begin
                $display("  FAIL  %0d addresses wrong", bad);
                errors = errors + 1;
            end else begin
                $display("  pass  all 256 addresses");
            end
        end

        $display("");
        if (errors == 0) $display("Memory_Unit_tb: ALL TESTS PASSED");
        else             $display("Memory_Unit_tb: %0d TEST(S) FAILED", errors);
        $finish;
    end

endmodule
