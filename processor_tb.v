`timescale 1ns/1ps

module processor_tb();

    // Test bench signals
    reg clock;
    reg reset;

    // Serial interface signals
    wire [7:0] serial_out;
    wire serial_wren_out;
    wire serial_rden_out;

    // Monitoring signals
    wire [31:0] pc_out;
    wire [31:0] instruction_out;
    wire [31:0] alu_a_out;
    wire [31:0] alu_b_out;
    wire [31:0] alu_out_internal;

    // Instantiate the processor
    processor dut(
        .clock(clock),
        .reset(reset),
        
        .serial_in(8'b0),
        .serial_valid_in(1'b0),    // No valid input data
        .serial_ready_in(1'b1),    // Always ready to receive serial output
        .serial_rden_out(serial_rden_out),
        .serial_out(serial_out),
        .serial_wren_out(serial_wren_out),
        
        // Monitoring outputs
        .pc_out(pc_out),
        .instruction_out(instruction_out),
        .alu_a_out(alu_a_out),
        .alu_b_out(alu_b_out),
        .alu_out_internal(alu_out_internal)
    );

    // Generate clock at 50 MHz (20ns period)
    initial begin
        clock = 1'b0;
        reset = 1'b1;
        forever #10 clock = ~clock;
    end

    // Drop reset after 200 ns
    initial begin
        #200 reset = 1'b0;
    end

    // Display header for the trace output
    initial begin
        $display("# Time: 0 | PC: xxxxxxxx | Instr: 00000000 | ALU A: 00000000 | ALU B: 00000000 | ALU Out: 00000000 | Serial Out: xx");
    end

    // Monitor and display processor state
    always @(posedge clock) begin
        if (!reset) begin
            $display("# Time: %5d | PC: %08x | Instr: %08x | ALU A: %08x | ALU B: %08x | ALU Out: %08x | Serial WREN: %01x | Serial Out (ASCII): %02x", 
                     $time, pc_out, instruction_out, alu_a_out, alu_b_out, alu_out_internal, serial_wren_out, serial_wren_out ? serial_out : 8'h00);
            
            // Display when serial port is written to
            if (serial_wren_out) begin
                $display("# Time: [%5d] Serial Write: %c (%02x)", $time, serial_out, serial_out);
            end
            
            // Display when serial port is read from
            if (serial_rden_out) begin
                $display("# Time: [%5d] Serial Read Request", $time);
            end
        end else begin
            // Display during reset for debugging
            $display("# Time: %5d | RESET ACTIVE | PC: %08x", $time, pc_out);
        end
    end

    // Run simulation for a reasonable amount of time
    initial begin
        #10000 $finish;
    end

endmodule 