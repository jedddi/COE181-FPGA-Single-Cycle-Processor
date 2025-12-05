`timescale 1ns / 1ps

module control_tb;

    reg [31:0] instruction;
    wire RegDst;
    wire ALUSrc;
    wire MemToReg;
    wire RegWrite;
    wire MemRead;
    wire MemWrite;
    wire [5:0] ALUOp;

    // Instantiate the control module
    control uut (
        .instruction(instruction),
        .RegDst(RegDst),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUOp(ALUOp)
    );

    initial begin
        // Test R-type instruction: ADD
        instruction = {6'b000000, 5'd1, 5'd2, 5'd3, 5'd0, 6'b100000}; // ADD $3, $1, $2
        #10;
        $display("Testing ADD instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd32) $display("ALUOp incorrect for ADD");

        // Test LW instruction
        instruction = {6'b100011, 5'd1, 5'd2, 16'd4}; // LW $2, 4($1)
        #10;
        $display("Testing LW instruction:");
        if (RegDst !== 1'b0) $display("RegDst incorrect");
        if (ALUSrc !== 1'b1) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b1) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b1) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd32) $display("ALUOp incorrect for LW");

        // Test SW instruction
        instruction = {6'b101011, 5'd1, 5'd2, 16'd8}; // SW $2, 8($1)
        #10;
        $display("Testing SW instruction:");
        if (RegDst !== 1'b0) $display("RegDst incorrect");
        if (ALUSrc !== 1'b1) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b0) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b1) $display("MemWrite incorrect");
        if (ALUOp !== 6'd32) $display("ALUOp incorrect for SW");

        // Test ADDI instruction
        instruction = {6'b001000, 5'd1, 5'd2, 16'd10}; // ADDI $2, $1, 10
        #10;
        $display("Testing ADDI instruction:");
        if (RegDst !== 1'b0) $display("RegDst incorrect");
        if (ALUSrc !== 1'b1) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd32) $display("ALUOp incorrect for ADDI");

        // Test R-type instruction: SUB
        instruction = {6'b000000, 5'd4, 5'd5, 5'd6, 5'd0, 6'b100010}; // SUB $6, $4, $5
        #10;
        $display("Testing SUB instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd34) $display("ALUOp incorrect for SUB");

        // Test R-type instruction: AND
        instruction = {6'b000000, 5'd7, 5'd8, 5'd9, 5'd0, 6'b100100}; // AND $9, $7, $8
        #10;
        $display("Testing AND instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd36) $display("ALUOp incorrect for AND");

        // Test R-type instruction: OR
        instruction = {6'b000000, 5'd10, 5'd11, 5'd12, 5'd0, 6'b100101}; // OR $12, $10, $11
        #10;
        $display("Testing OR instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd37) $display("ALUOp incorrect for OR");

        // Test R-type instruction: NOR
        instruction = {6'b000000, 5'd13, 5'd14, 5'd15, 5'd0, 6'b100111}; // NOR $15, $13, $14
        #10;
        $display("Testing NOR instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd39) $display("ALUOp incorrect for NOR");

        // Test R-type instruction: XOR
        instruction = {6'b000000, 5'd16, 5'd17, 5'd18, 5'd0, 6'b100110}; // XOR $18, $16, $17
        #10;
        $display("Testing XOR instruction:");
        if (RegDst !== 1'b1) $display("RegDst incorrect");
        if (ALUSrc !== 1'b0) $display("ALUSrc incorrect");
        if (MemToReg !== 1'b0) $display("MemToReg incorrect");
        if (RegWrite !== 1'b1) $display("RegWrite incorrect");
        if (MemRead !== 1'b0) $display("MemRead incorrect");
        if (MemWrite !== 1'b0) $display("MemWrite incorrect");
        if (ALUOp !== 6'd38) $display("ALUOp incorrect for XOR");

        $display("All tests completed.");
        $finish;
    end

endmodule