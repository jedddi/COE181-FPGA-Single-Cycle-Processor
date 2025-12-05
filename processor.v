`timescale 1ns / 1ps

module processor(
    input clock,
    input reset,

    // Serial I/O ports
    input [7:0] serial_in,
    input serial_valid_in,
    input serial_ready_in,
    output [7:0] serial_out,
    output serial_rden_out,
    output serial_wren_out,
    
    // Monitoring outputs for debugging
    output wire [31:0] pc_out,
    output wire [31:0] instruction_out,
    output wire [31:0] alu_a_out,
    output wire [31:0] alu_b_out,
    output wire [31:0] alu_out_internal
);

    // Program Counter (PC) signals
    wire [31:0] pc;
    wire [31:0] pc_next;

    // Instruction signals
    wire [31:0] instruction;
    wire [5:0] opcode = instruction[31:26];
    wire [4:0] rs     = instruction[25:21];
    wire [4:0] rt     = instruction[20:16];
    wire [4:0] rd     = instruction[15:11];
    wire [15:0] immediate = instruction[15:0];
    wire [5:0] funct  = instruction[5:0];

    // Control signals
    wire RegDst;
    wire ALUSrc;
    wire MemToReg;
    wire RegWrite;
    wire MemRead;
    wire MemWrite;
    wire [5:0] ALUOp;

    // Register File signals
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] write_data;
    wire [4:0]  write_reg;

    // ALU signals
    wire [31:0] alu_result;
    wire [31:0] alu_operand_b;
    wire branch_out;
    wire jump_out;

    // Data Memory signals
    wire [31:0] mem_read_data;
    wire [1:0] size_in = 2'b11; // Hardwired as per instructions

    // Sign Extender output
    wire [31:0] sign_ext_immediate;

    // PC Register
    pc_reg pc_register (
        .clk(clock),
        .rst(reset),
        .pc_next(pc_next),
        .pc(pc)
    );

    // Instruction ROM
    inst_rom #(
//    .INIT_PROGRAM("C:/Users/Roman/Desktop/1811_files/lab7_test/lab7-test.inst_rom.memh")
		.INIT_PROGRAM("D:/Jed/Documents/IIT/4th Year/COE181/1811_lab/1811_lab/1811_files/nb-helloworld/nbhelloworld.inst_rom.memh")
	 ) instruction_memory (
        .clock(clock),
        .reset(reset),
        .addr_in(pc),
        .data_out(instruction)
    );

    // Control Unit
    control control_unit (
        .instruction(instruction),
        .RegDst(RegDst),
        .ALUSrc(ALUSrc),
        .MemToReg(MemToReg),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUOp(ALUOp)
    );

    // Write Register Mux
    mux2 #(.WIDTH(5)) write_reg_mux (
        .in0(rt),
        .in1(rd),
        .sel(RegDst),
        .out(write_reg)
    );

    // Register File
    reg_file register_file (
        .clk(clock),
        .rst(reset),
        .read_reg1(rs),
        .read_reg2(rt),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(RegWrite),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Sign Extender
    sign_extender sign_ext (
        .in(immediate),
        .out(sign_ext_immediate)
    );

    // ALU Operand B Mux
    mux2 #(.WIDTH(32)) alu_operand_b_mux (
        .in0(read_data2),
        .in1(sign_ext_immediate),
        .sel(ALUSrc),
        .out(alu_operand_b)
    );

    // ALU
    alu alu_unit (
        .Func_in(ALUOp),
        .A_in(read_data1),
        .B_in(alu_operand_b),
        .O_out(alu_result),
        .Branch_out(branch_out),
        .Jump_out(jump_out)
    );

    // Data Memory
    data_memory #(
//    .INIT_PROGRAM0("C:/Users/Roman/Desktop/1811_files/lab7_test/lab7-test.data_ram0.memh"),
//    .INIT_PROGRAM1("C:/Users/Roman/Desktop/1811_files/lab7_test/lab7-test.data_ram1.memh"),
//    .INIT_PROGRAM2("C:/Users/Roman/Desktop/1811_files/lab7_test/lab7-test.data_ram2.memh"),
//    .INIT_PROGRAM3("C:/Users/Roman/Desktop/1811_files/lab7_test/lab7-test.data_ram3.memh")
		.INIT_PROGRAM0("D:/Jed/Documents/IIT/4th Year/COE181/1811_lab/1811_lab/1811_files/nb-helloworld/nbhelloworld.data_ram0.memh"),
		.INIT_PROGRAM1("D:/Jed/Documents/IIT/4th Year/COE181/1811_lab/1811_lab/1811_files/nb-helloworld/nbhelloworld.data_ram1.memh"),
		.INIT_PROGRAM2("D:/Jed/Documents/IIT/4th Year/COE181/1811_lab/1811_lab/1811_files/nb-helloworld/nbhelloworld.data_ram2.memh"),
		.INIT_PROGRAM3("D:/Jed/Documents/IIT/4th Year/COE181/1811_lab/1811_lab/1811_files/nb-helloworld/nbhelloworld.data_ram3.memh")
	 ) data_memory_unit (
        .clock(clock),
        .reset(reset),
        .addr_in(alu_result),
        .writedata_in(read_data2),
        .re_in(MemRead),
        .we_in(MemWrite),
        .readdata_out(mem_read_data),
        .size_in(size_in),
        // Serial I/O connections
        .serial_in(serial_in),
        .serial_valid_in(serial_valid_in),
        .serial_ready_in(serial_ready_in),
        .serial_out(serial_out),
        .serial_rden_out(serial_rden_out),
        .serial_wren_out(serial_wren_out)
    );

    // Write Data Mux for Register File
    mux2 #(.WIDTH(32)) write_data_mux (
        .in0(alu_result),
        .in1(mem_read_data),
        .sel(MemToReg),
        .out(write_data)
    );

    // PC Update Logic (for now, PC = PC + 4)
    wire [31:0] pc_plus_4;

    adder pc_incrementer (
        .a(pc),
        .b(32'd4),
        .sum(pc_plus_4)
    );

    // Since branches are not implemented yet, PC next is always PC + 4
    assign pc_next = pc_plus_4;

    // Monitoring signal assignments
    assign pc_out = pc;
    assign instruction_out = instruction;
    assign alu_a_out = read_data1;
    assign alu_b_out = alu_operand_b;
    assign alu_out_internal = alu_result;

//	// TESTING
//	always @(posedge clock) begin
//		 if (!reset) begin
//			  $display("Time: %0t | PC: %h | Instruction: %h", $time, pc, instruction);
//		 end
//	end
//
//	always @(posedge clock) begin
//		 if (!reset) begin
//			  $display("RegWrite: %b | ALUSrc: %b | ALUOp: %h", RegWrite, ALUSrc, ALUOp);
//		 end
//	end


endmodule