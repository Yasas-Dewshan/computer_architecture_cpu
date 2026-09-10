`timescale 1ns/100ps
module alu(DATA1, DATA2, RESULT, SELECT, ZERO);

    // 8 bit inputs
    input [7:0] DATA1;
    input [7:0] DATA2;

    // Selector input for the function
    input [2:0] SELECT;

    // Output stored to a register
    output reg [7:0] RESULT;

    // ZERO output - Needs to be a wire to be assinged a value
    output wire ZERO;

    // Outputs of the function modules
    wire [7:0] add_out;
    wire [7:0] and_out;
    wire [7:0] or_out;
    wire [7:0] forward_out;


    // Start the modules at the same time
    // Forward
    forward_module f1(
        .DATA2(DATA2),
        .RESULT(forward_out)
    );

    // Add
    add_module u2 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(add_out)
    );

    // And
    and_module u3 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(and_out)
    );

    // Or
    or_module u4 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(or_out)
    );

    // MUX for selection
    // Using the switch-case method
    always @(*) begin
        
        case (SELECT)

            // Make the RESULT the corresponding output according to the SELECT input
            3'b000: RESULT = forward_out;

            3'b001: RESULT = add_out;

            3'b010: RESULT = and_out;

            3'b011: RESULT = or_out;

            default: RESULT = 8'b00000000; // Invalid selctor handle

        endcase

    

    end


    // Setting the ZERO output using the ALU result 
    // If ALU result=0 then zero=1 else 0
    assign ZERO = (RESULT == 8'b00000000);


endmodule
