`timescale 1ns/100ps
module cpu(
    output reg [31:0] PC,
    input CLK,
    input RESET
);

    // Control Unit Control signals
    wire [2:0] select;
    wire write_enable;
    wire jump;
    wire branch;
    wire zero;

    // ALU Control Signals
    wire [7:0] data1;
    wire [7:0] data2;
    wire [7:0] alu_result;
  
  
    // Instruction from cache and memory

    wire [31:0] INSTRUCTION;
    wire icache_busywait;
    wire dcache_busywait;




    // Global bbusywait for stalling both data and instruction caches
    wire busywait = icache_busywait || dcache_busywait;






    // Instruction cache
    instruction_cache icache(
        .clock(CLK),
        .read(1'b1),              // CPU always needs an instruction every cycle
        .address(PC[9:0]),
        .instword(INSTRUCTION),
        .busywait(icache_busywait)
    );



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
    
    // READ and WRITE signals
    wire mem_read;
    wire mem_write;

   

    // Signal for writeback
    wire mem_to_reg;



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
    wire branchANDzero;
    assign branchANDzero = branch & zero;


    // MUX for PC
    // This decides whether to go to next instruction, Brach target or jump to an instruction with an offset based on jump and brachANDzero signals
    wire [31:0] pc_mux_out;

    assign pc_mux_out =
        (jump) ? jump_target :
        (branchANDzero) ? jump_target : 
        next_pc;






    // PC update move the instruction memory address by adding 4
    // Every postive edge check for reset signal and update the PC accordingly
    always @(posedge CLK) begin

        // If RESET=1 PC=0 else PC=PC+4
        if (RESET)

            // Dealy of 1 time unit to write to PC
            #1 PC <= 32'd0;

        // Check if the busywait signal is free before updating the PC
        else if (!busywait)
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

        // BRANCH and JUMP control signals
        .jump(jump),
        .branch(branch),

        // LOAD and STORE control signals
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .address_select(address_select)
    );



    // Reg file
    reg_file rf(
        // Writeback data selected from ALU or cache
        .WRITEDATA(write_back_data),

        // Ouputs
        .REGOUT1(data1),
        .REGOUT2(data2),

        // These 3 directly comes from the instruction
        .WRITEREG(rd[2:0]),
        .READREG1(rt[2:0]),
        .READREG2(rs[2:0]),

        // From Control unit 
        .WRITEENABLE(write_enable && !busywait),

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
    wire [7:0] alu_data2;
    assign alu_data2 = (im_select) ? immediate : sub_data2;





    // cache block

    // Data cache signals

    // cache location to access
    wire [7:0] mem_address;

    // Value to store when writing
    wire [7:0] mem_writedata;

    // Value returned during reading
    wire [7:0] mem_readdata;


    // Connect to cache before memory
    dcache data_cache(

        .clock(CLK),
        .reset(RESET),

        // CPU interface
        // READ and WRITE signals are generated from instruction cache busywait signal as well
        .read(mem_read && !icache_busywait),
        .write(mem_write  && !icache_busywait),



        .address(mem_address),
        .writedata(mem_writedata),
        .readdata(mem_readdata),
        .busywait(dcache_busywait)

    );

    // Assign the register file value to writedata
    assign mem_writedata = data1;

    // This selects whether the address comes from a reg or immediate value
    // For immediate 1, for reg 0
    wire address_select;

    // Choose immediate or reg value for address according to the address select signal
    assign mem_address = (address_select) ? immediate : data2;


    // Write back data 
    wire [7:0] write_back_data;

    // Write back data is selected from signal either read data from memory or ALU result
    assign write_back_data = (mem_to_reg) ? mem_readdata : alu_result;

    





    // ALU
    alu alu_unit(
        .DATA1(data1),
        .DATA2(alu_data2),
        .RESULT(alu_result),
        .SELECT(select),
        .ZERO(zero)
    );


    

endmodule