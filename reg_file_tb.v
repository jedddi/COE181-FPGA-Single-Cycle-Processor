`timescale 1ns / 1ps

module reg_file_tb;

    reg clk;
    reg rst;
    reg [4:0] read_reg1;
    reg [4:0] read_reg2;
    reg [4:0] write_reg;
    reg [31:0] write_data;
    reg reg_write;
    wire [31:0] read_data1;
    wire [31:0] read_data2;

    // Instantiate the reg_file module
    reg_file uut (
        .clk(clk),
        .rst(rst),
        .read_reg1(read_reg1),
        .read_reg2(read_reg2),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // Clock with 10 ns period

    initial begin
        // Initialize inputs
        rst = 1;
        reg_write = 0;
        write_reg = 0;
        write_data = 0;
        read_reg1 = 0;
        read_reg2 = 0;

        // Apply reset
        #10;
        rst = 0;

        // Wait for reset to propagate
        #10;

        // Test 1: Write to register $1 and read back
        write_reg = 5'd1;
        write_data = 32'hAAAAAAAA;
        reg_write = 1;
        #10; // Wait for clock edge

        reg_write = 0; // Disable write
        read_reg1 = 5'd1;
        #5; // Wait for read

        if (read_data1 !== 32'hAAAAAAAA)
            $display("Test 1 Failed: Expected 0xAAAAAAAA, got 0x%H", read_data1);
        else
            $display("Test 1 Passed: Register $1 correctly holds 0x%H", read_data1);

        // Test 2: Write to register $2 and read back
        write_reg = 5'd2;
        write_data = 32'h55555555;
        reg_write = 1;
        #10; // Wait for clock edge

        reg_write = 0; // Disable write
        read_reg1 = 5'd2;
        #5; // Wait for read

        if (read_data1 !== 32'h55555555)
            $display("Test 2 Failed: Expected 0x55555555, got 0x%H", read_data1);
        else
            $display("Test 2 Passed: Register $2 correctly holds 0x%H", read_data1);

        // Test 3: Attempt to write to register $0 (should remain zero)
        write_reg = 5'd0;
        write_data = 32'hFFFFFFFF;
        reg_write = 1;
        #10; // Wait for clock edge

        reg_write = 0; // Disable write
        read_reg1 = 5'd0;
        #5; // Wait for read

        if (read_data1 !== 32'h00000000)
            $display("Test 3 Failed: Register $0 changed value to 0x%H", read_data1);
        else
            $display("Test 3 Passed: Register $0 remains 0x%H", read_data1);

        // Test 4: Read from two registers simultaneously
        read_reg1 = 5'd1;
        read_reg2 = 5'd2;
        #5; // Wait for read

        if (read_data1 !== 32'hAAAAAAAA || read_data2 !== 32'h55555555)
            $display("Test 4 Failed: Expected 0x%H and 0x%H, got 0x%H and 0x%H", 32'hAAAAAAAA, 32'h55555555, read_data1, read_data2);
        else
            $display("Test 4 Passed: Read data1 = 0x%H, Read data2 = 0x%H", read_data1, read_data2);

        // Test 5: Write to register $31 and read back
        write_reg = 5'd31;
        write_data = 32'h12345678;
        reg_write = 1;
        #10; // Wait for clock edge

        reg_write = 0; // Disable write
        read_reg1 = 5'd31;
        #5; // Wait for read

        if (read_data1 !== 32'h12345678)
            $display("Test 5 Failed: Expected 0x12345678, got 0x%H", read_data1);
        else
            $display("Test 5 Passed: Register $31 correctly holds 0x%H", read_data1);

        // Test 6: Check that other registers remain unchanged
        read_reg1 = 5'd3; // Should be 0
        read_reg2 = 5'd4; // Should be 0
        #5; // Wait for read

        if (read_data1 !== 32'h00000000 || read_data2 !== 32'h00000000)
            $display("Test 6 Failed: Registers $3 and $4 changed values");
        else
            $display("Test 6 Passed: Registers $3 and $4 are 0x%H and 0x%H", read_data1, read_data2);

        // Test 7: Multiple writes in succession
        // Write to $5
        write_reg = 5'd5;
        write_data = 32'hDEADBEEF;
        reg_write = 1;
        #10; // Wait for clock edge

        // Write to $6
        write_reg = 5'd6;
        write_data = 32'hFEEDFACE;
        #10; // Wait for clock edge

        reg_write = 0; // Disable write
        read_reg1 = 5'd5;
        read_reg2 = 5'd6;
        #5; // Wait for read

        if (read_data1 !== 32'hDEADBEEF || read_data2 !== 32'hFEEDFACE)
            $display("Test 7 Failed: Expected 0xDEADBEEF and 0xFEEDFACE, got 0x%H and 0x%H", read_data1, read_data2);
        else
            $display("Test 7 Passed: Read data1 = 0x%H, Read data2 = 0x%H", read_data1, read_data2);

        // Test 8: Verify asynchronous reads
        read_reg1 = 5'd1;
        read_reg2 = 5'd2;
        reg_write = 0;
        #1; // Minimal wait to check asynchronous behavior

        if (read_data1 !== 32'hAAAAAAAA || read_data2 !== 32'h55555555)
            $display("Test 8 Failed: Asynchronous read failed");
        else
            $display("Test 8 Passed: Asynchronous read successful");

        // Test 9: Write to and read from same register in same cycle
        write_reg = 5'd7;
        write_data = 32'hCAFEBABE;
        reg_write = 1;
        read_reg1 = 5'd7;
        #10; // Wait for clock edge

        reg_write = 0;
        #5; // Wait for read

        if (read_data1 !== 32'hCAFEBABE)
            $display("Test 9 Failed: Expected 0xCAFEBABE, got 0x%H", read_data1);
        else
            $display("Test 9 Passed: Register $7 correctly holds 0x%H", read_data1);

        // End of tests
        $display("All tests completed.");
        $finish;
    end

endmodule
