`timescale 1ns / 1ps

//=============================================================================
// Helper Module: Clock Divider
// Creates a slow clock signal for visible animations.
//=============================================================================
module clock_divider (
    input clk_in,
    input reset,
    output reg clk_out
);
    reg [23:0] counter = 0;
    // For a 50MHz clock from the board, this creates a ~4Hz signal
    localparam DIVISOR = 24'd6250000;

    always @(posedge clk_in or posedge reset)
    begin
        if (reset) begin
            counter <= 0;
            clk_out <= 0;
        end else if (counter == DIVISOR - 1) begin
            counter <= 0;
            clk_out <= ~clk_out;
        end else begin
            counter <= counter + 1;
        end
    end
endmodule

//=============================================================================
// Helper Module: Hex to 7-Segment Decoder
// This converts 4-bit hex values to 7-segment display patterns.
//=============================================================================
module hexTo7Seg(
    input [3:0] hex,  // 4-bit input to represent hexadecimal digits
    output reg [6:0] seg  // 7-bit output for 7-segment display
);

always @(*) begin
    case (hex)
        4'b0000: seg = 7'b1000000; // 0
        4'b0001: seg = 7'b1111001; // 1
        4'b0010: seg = 7'b0100100; // 2
        4'b0011: seg = 7'b0110000; // 3
        4'b0100: seg = 7'b0011001; // 4
        4'b0101: seg = 7'b0010010; // 5
        4'b0110: seg = 7'b0000010; // 6
        4'b0111: seg = 7'b1111000; // 7
        4'b1000: seg = 7'b0000000; // 8
        4'b1001: seg = 7'b0010000; // 9
        4'b1010: seg = 7'b0001000; // A
        4'b1011: seg = 7'b0000011; // b
        4'b1100: seg = 7'b1000110; // C
        4'b1101: seg = 7'b0100001; // d
        4'b1110: seg = 7'b0000110; // E
        4'b1111: seg = 7'b0001110; // Middle segment only (dash)
        default: seg = 7'b0111111; // Blank display for invalid input
    endcase
end

endmodule


//=============================================================================
// Main Module: Processor Wrapper
//=============================================================================
module processor_wrapper(
	input [9:0] SW,
	input [3:0] KEY,
	output [6:0] hex_display0,
	output [6:0] hex_display1,
	output [6:0] hex_display2,
	output [6:0] hex_display3,
	output [6:0] hex_display4,
	output [6:0] hex_display5
);

    //-----------------------------------------------------
    // 1. Wires for connecting to the processor's outputs
    //-----------------------------------------------------
    wire [31:0] pc_out;
    wire [31:0] instruction_out;
    wire [31:0] alu_a_out;
    wire [31:0] alu_b_out;
    wire [31:0] alu_out_internal;
    wire [7:0]  serial_out;
    wire        serial_wren_out;
    wire        serial_rden_out;


    //-----------------------------------------------------
    // 2. Instantiation of processor module
    //-----------------------------------------------------
    processor main_processor (
        .clock(KEY[0]),
        .reset(SW[9]),

        // Serial IO Ports
        .serial_in(8'b0), // Not used in this setup
        .serial_valid_in(1'b0), // Not used
        .serial_ready_in(1'b1), // Assume serial is always ready
        .serial_rden_out(serial_rden_out),
        .serial_out(serial_out),
        .serial_wren_out(serial_wren_out),

        // Monitoring Ports
        .pc_out(pc_out),
        .instruction_out(instruction_out),
        .alu_a_out(alu_a_out),
        .alu_b_out(alu_b_out),
        .alu_out_internal(alu_out_internal)
    );

    //-----------------------------------------------------
    // 3. Output Selection Multiplexer
    // SW[3:1] selects which processor output to display:
    // 000 (0): pc_out
    // 001 (1): instruction_out  
    // 010 (2): alu_a_out
    // 011 (3): alu_b_out
    // 100 (4): alu_out_internal
    // 101 (5): serial_out (extended to 32-bit)
    // 110 (6): Reserved
    // 111 (7): Reserved
    //-----------------------------------------------------
    reg [31:0] selected_value;
    
    always @(*) begin
        case(SW[3:1])
            3'b000: selected_value = pc_out;
            3'b001: selected_value = instruction_out;
            3'b010: selected_value = alu_a_out;
            3'b011: selected_value = alu_b_out;
            3'b100: selected_value = alu_out_internal;
            3'b101: selected_value = {24'b0, serial_out}; // Extend 8-bit serial to 32-bit
            default: selected_value = 32'h0; // Default to zero for reserved values
        endcase
    end

    //-----------------------------------------------------
    // 4. Display Logic
    // SW[0] = 0: Show first 6 nibbles (bits [31:8])
    // SW[0] = 1: Show last 2 nibbles (bits [7:0]) on rightmost displays
    //-----------------------------------------------------
    reg [3:0] hex0, hex1, hex2, hex3, hex4, hex5;

    always @(*) begin
        if (SW[0]) begin
            // Show last 2 nibbles on rightmost displays, show dash on others
            hex5 = 4'hF; // Show middle segment only (dash)
            hex4 = 4'hF; // Show middle segment only (dash)
            hex3 = 4'hF; // Show middle segment only (dash)
            hex2 = 4'hF; // Show middle segment only (dash)
            hex1 = selected_value[7:4];   // Second-to-last nibble
            hex0 = selected_value[3:0];   // Last nibble
        end else begin
            // Show first 6 nibbles (most significant)
            hex5 = selected_value[31:28]; // Most significant nibble
            hex4 = selected_value[27:24];
            hex3 = selected_value[23:20];
            hex2 = selected_value[19:16];
            hex1 = selected_value[15:12];
            hex0 = selected_value[11:8];  // 6th nibble from left
        end
    end

    //-----------------------------------------------------
    // 5. Final Display Driver Instantiation
    //-----------------------------------------------------
    hexTo7Seg h0 (.hex(hex0), .seg(hex_display0));
    hexTo7Seg h1 (.hex(hex1), .seg(hex_display1));
    hexTo7Seg h2 (.hex(hex2), .seg(hex_display2));
    hexTo7Seg h3 (.hex(hex3), .seg(hex_display3));
    hexTo7Seg h4 (.hex(hex4), .seg(hex_display4));
    hexTo7Seg h5 (.hex(hex5), .seg(hex_display5));

endmodule 