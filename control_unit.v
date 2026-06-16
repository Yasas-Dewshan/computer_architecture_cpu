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

    // BEQ and BNE signal
    output reg branch,

    // Shifting direction signal
    output reg direction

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

    // direction=x by default as 1,0 both has different meanings
    direction = 1'bx;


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
            select = 3'b001; // For subtraction in ALU to check zero
            sub = 1'b1; // sub=1 for beq as well
        
            
        end


        // bne
        8'b00001100: begin

            branch = 1'b1;
            select = 3'b001; // same as beq
            sub = 1'b1;

        end

        // sll
        8'b00001101: begin

            // New select signal for sll
            select = 3'b100;
            im = 1'b1;      // Need the immediate signal to read the shift amount correctly
            write_enable = 1'b1;
            direction = 1'b0;       // Left shifting signal

        end


        // srl
        8'b00001110: begin

            // New select signal for srl
            select = 3'b100;
            im = 1'b1;  
            write_enable = 1'b1;
            direction = 1'b1;       // Right shifting signal

        end

        // mul
        8'b00001111: begin

            // New select signal for mul
            select = 3'b110;
            write_enable = 1'b1;

        end


        // sra
        8'b00010000: begin

            select = 3'b110;
            write_enable = 1'b1;

        end

        // ror
        8'b00010001: begin 
            
            select = 3'b101;
            write_enable = 1'b1;
        end


    endcase

end

endmodule