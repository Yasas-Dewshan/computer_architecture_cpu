`timescale 1ns/100ps
module control_unit(

    // Only takes opcode
    input [7:0] opcode,

    // Ouputs writeenable
    output reg write_enable,

    // For ALU
    output reg [2:0] select,
    
    // For immediate select in ALU
    output reg im,

    // Sub signal
    output reg sub,

    // Jump Signal
    output reg jump,

    // BEQ signal
    output reg branch,

    // READ and WRITE signal
    output reg mem_read,
    output reg mem_write,

    // Writeback signal
    output reg mem_to_reg,

    // Address source selector
    output reg address_select
);

always @(*) begin

    
    
    // Default values for control signals
    select = 3'b000;

    // Write enable = 0
    write_enable = 1'b0;

    // Immediate value=0 by default
    im = 1'b0;

    // sub=0 by deafault
    sub = 1'b0;

    // jump=0 by default
    jump = 1'b0;

    // beq=0 by default
    branch = 1'b0;

    // Defaults for READ and WRITE signals
    mem_read = 1'b0;
    mem_write = 1'b0;

    // Writeback and address select defaults
    mem_to_reg = 1'b0;

    address_select = 1'b0;






    // Checking each opcode case and assigning control signals accordinglyx 
    case(opcode)

        // loadi
        8'b00000000: begin
            select = 3'b000;
            write_enable = 1'b1;
            im = 1'b1;   
        end

        // mov
        8'b00000001: begin
            
            select = 3'b000;
            write_enable = 1'b1;
        
        end

        // add
        8'b00000010: begin
            
            select = 3'b001;
            write_enable = 1'b1;
       
        end

        // sub
        8'b00000011: begin
            
            select = 3'b001;
            write_enable = 1'b1;
            sub = 1'b1; // sub=1 here
        end

        // and
        8'b00000100: begin
            
            select = 3'b010;
            write_enable = 1'b1;
            
        end

        // or
        8'b00000101: begin
            
            select = 3'b011;
            write_enable = 1'b1;
            
        end

        // j
        8'b00000110: begin  

            jump = 1'b1;
            write_enable = 1'b1;

        end

        // beq
        8'b00000111: begin 

            branch = 1'b1;
            select = 3'b001; // For add in ALU to check zero
            sub = 1'b1; // sub=1 for beq as well
        
            
        end


        // lwd
        8'b00001000: begin

            // DO READ operation
            mem_read = 1;

            // WRITEBACK is needed to reg
            mem_to_reg = 1;

            // Register Address
            address_select = 0; 

            // Need WRITE ENABLE
            write_enable = 1'b1;


        end

        // lwi
        8'b00001001: begin

            // DO READ operation
            mem_read = 1;

            // WRITEBACK is needed to reg
            mem_to_reg = 1;

            // Immediate Address
            address_select = 1; 

            // Need WRITE ENABLE
            write_enable = 1'b1;


        end



        // swd
        8'b00001010: begin

            // DO WRITE operation
            mem_write = 1;

            // Register Address
            address_select = 0; 


        end

        // swi
        8'b00001011: begin

            // DO WRITE operation
            mem_write = 1;

            // Immediate Address
            address_select = 1; 


        end


    endcase

end

endmodule