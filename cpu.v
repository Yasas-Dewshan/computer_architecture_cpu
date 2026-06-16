module cpu(
    output reg [31:0] PC,
    input [31:0] INSTRUCTION,
    input CLK,
    input RESET
);

    // Control Unit Control signals
    wire [2:0] select;
    wire write_enable;


    // ALU Control Signals
    wire [7:0] data1;
    wire [7:0] data2;
    wire [7:0] alu_result;
  
  
    // Instruction decoding
    // 1 time unit delay for instruction decoding

    // Goes to Control unit
    wire [7:0] opcode;
    assign #1 opcode = INSTRUCTION[31:24];

    // Destination register
    // This is used for j instruction immediate value reading and first 16 bit are ignored
    wire [7:0] rd;
    assign  rd = INSTRUCTION[23:16];

    // Immediate value
    wire [7:0] rt;
    assign  rt = INSTRUCTION[15:8];
    
    // Source register
    wire [7:0] rs;
    assign  rs = INSTRUCTION[7:0];

    // Immediate value for ALU Used for loadi instruction
    wire [7:0] immediate;
    assign  immediate = INSTRUCTION[7:0];
    







    // Jump instruction and PC handling

    // rd has the immediate value
    wire [7:0] jump_offset = rd;

    wire [31:0] next_pc;
    assign next_pc = PC + 32'd4;
    
    // Getting the jump target address
    wire [31:0] jump_target;

    // 2 units of delay
    // Using 24 infront extends the sign bit to make it a 32 bit number and then shifting left by 2 to get the word address
    assign #2 jump_target = next_pc + ({{24{jump_offset[7]}}, jump_offset} << 2);


    // BEQ instruction handling
    wire branch_beq;
    assign branch_beq = branch & zero;

    // BNE instruction handling
    // Here the same logic as beq is used but with invert value of zero signal to check for not equal condition
    wire branch_bne;
    assign branch_bne = branch & ~zero;


    // MUX for PC
    // This decides whether to go to next instruction, Brach target or jump to an instruction with an offset based on jump and brachANDzero signals
    wire [31:0] pc_mux_out;

    assign pc_mux_out =
        (jump) ? jump_target :
        (branch_beq | branch_bne) ? jump_target : //Only one is active at a given time either equal or not
        next_pc;






    // PC update move the instruction memory address by adding 4
    // Every postive edge check for reset signal and update the PC accordingly
    always @(posedge CLK) begin

        // If RESET=1 PC=0 else PC=PC+4
        if (RESET)

            // Dealy of 1 time unit to write to PC
            #1 PC <= 32'd0;

        else
            #1 PC <= pc_mux_out;
    end


    // Immediate wire
    wire im_select;

    // Sub wire
    wire sub;

    // Control unit - Only takes the opcode 
    control_unit cu(
        .opcode(opcode),
        .select(select),
        .write_enable(write_enable),
        .im(im_select),
        .sub(sub),
        .jump(jump),
        .branch(branch),
        .direction(direction)
    );



    // Reg file
    reg_file rf(
        // ALU result 
        .WRITEDATA(alu_result),

        // Ouputs
        .REGOUT1(data1),
        .REGOUT2(data2),

        // These 3 directly comes from the instruction
        .WRITEREG(rd[2:0]),
        .READREG1(rt[2:0]),
        .READREG2(rs[2:0]),

        // From Control unit - For now always 1
        .WRITEENABLE(write_enable),

        // Seperate signals
        .CLK(CLK),
        .RESET(RESET)
    );
    
    

    // Wire coming out of sub MUX to Immediate MUX
    wire [7:0] sub_data2;
    wire [7:0] two_comp;

    // Setting the 1 time unit delay for the 2's complement operation
    assign #1 two_comp = ~data2 + 8'b00000001;

    // MUX btw 2 cmp and data2 with sub signal
    assign sub_data2 = (sub) ? two_comp : data2;



    // Wire coming out of Immediate MUX to ALU
    // This is used in sll and srl as well to forward the immediate value to ALU
    wire [7:0] alu_data2;
    assign alu_data2 = (im_select) ? immediate : sub_data2;





    // ALU
    alu alu_unit(
        .DATA1(data1),
        .DATA2(alu_data2),
        .RESULT(alu_result),
        .DIRECTION(direction),
        .SELECT(select),
        .ZERO(zero)
    );


    

endmodule