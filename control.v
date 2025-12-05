`timescale 1ns / 1ps

module control(
    input [31:0] instruction,
    output reg RegDst,
    output reg ALUSrc,
    output reg MemToReg,
    output reg RegWrite,
    output reg MemRead,
    output reg MemWrite,
    output reg [5:0] ALUOp
);

    // Extract opcode and function code from the instruction
    wire [5:0] opcode = instruction[31:26];
    wire [5:0] funct  = instruction[5:0];

    always @(*) begin
        // Default control signals
        RegDst   = 1'b0;
        ALUSrc   = 1'b0;
        MemToReg = 1'b0;
        RegWrite = 1'b0;
        MemRead  = 1'b0;
        MemWrite = 1'b0;
        ALUOp    = 6'd0;

        case (opcode)
            6'b000000: begin // R-type instructions
                RegDst   = 1'b1;   // Write to rd
                ALUSrc   = 1'b0;   // ALU second operand from register
                MemToReg = 1'b0;   // Write ALU result to register
                RegWrite = 1'b1;   // Enable register write
                MemRead  = 1'b0;
                MemWrite = 1'b0;
                case (funct)
                    6'b100000: ALUOp = 6'd32; // ADD
                    6'b100010: ALUOp = 6'd34; // SUB
                    6'b100100: ALUOp = 6'd36; // AND
                    6'b100101: ALUOp = 6'd37; // OR
                    6'b100111: ALUOp = 6'd39; // NOR
                    6'b100110: ALUOp = 6'd38; // XOR
                    default:   ALUOp = 6'd0;  // Undefined
                endcase
            end
            6'b100011: begin // LW
                RegDst   = 1'b0;   // Write to rt
                ALUSrc   = 1'b1;   // ALU second operand from immediate
                MemToReg = 1'b1;   // Write data memory output to register
                RegWrite = 1'b1;   // Enable register write
                MemRead  = 1'b1;   // Enable memory read
                MemWrite = 1'b0;
                ALUOp    = 6'd32;  // ALU performs ADD to calculate address
            end
            6'b101011: begin // SW
                RegDst   = 1'b0;
                ALUSrc   = 1'b1;   // ALU second operand from immediate
                MemToReg = 1'b0;
                RegWrite = 1'b0;
                MemRead  = 1'b0;
                MemWrite = 1'b1;   // Enable memory write
                ALUOp    = 6'd32;  // ALU performs ADD to calculate address
            end
            6'b001000: begin // ADDI
                RegDst   = 1'b0;   // Write to rt
                ALUSrc   = 1'b1;   // ALU second operand from immediate
                MemToReg = 1'b0;   // Write ALU result to register
                RegWrite = 1'b1;   // Enable register write
                MemRead  = 1'b0;
                MemWrite = 1'b0;
                ALUOp    = 6'd32;  // ALU performs ADD
            end
            default: begin
                // Handle undefined opcodes
                RegDst   = 1'b0;
                ALUSrc   = 1'b0;
                MemToReg = 1'b0;
                RegWrite = 1'b0;
                MemRead  = 1'b0;
                MemWrite = 1'b0;
                ALUOp    = 6'd0;
            end
        endcase
    end
endmodule