module alu(DATA1, DATA2, RESULT, SELECT, DIRECTION, ZERO);

    // 8 bit inputs
    input [7:0] DATA1;
    input [7:0] DATA2;

    // Selector input for the function
    input [2:0] SELECT;

    // Direction control signal
    input DIRECTION;

    // Output stored to a register
    output reg [7:0] RESULT;

    // ZERO output - Needs to be a wire to be assinged a value
    output wire ZERO;

    // Outputs of the function modules
    wire [7:0] add_out;
    wire [7:0] and_out;
    wire [7:0] or_out;
    wire [7:0] forward_out;
    wire [7:0] shift_out;
    wire [7:0] mul_out;
    wire [7:0] sra_out;
    wire [7:0] ror_out;


    // Start the modules at the same time
    // Forward
    forward_module u1(
        .DATA2(DATA2),
        .RESULT(forward_out)
    );



    // ALL IMPLEMENTED MODULES IN THE ALU 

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

    // Both shifts
    shift_module u5 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .DIRECTION(DIRECTION),
        .RESULT(shift_out)
    );

    // Mul
    mul_module u6 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(mul_out)
    );

    // sra
    sra_module u7 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(sra_out)
    );

    // ror
    ror_module u8 (
        .DATA1(DATA1),
        .DATA2(DATA2),
        .RESULT(ror_out)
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

            3'b100: RESULT = shift_out;

            3'b101: RESULT = ror_out;

            3'b110: RESULT = mul_out;

            3'b111: RESULT = sra_out;

            default: RESULT = 8'b00000000; // Invalid selector handle

        endcase

    

    end


    // Setting the ZERO output
    assign ZERO = (RESULT == 8'b00000000);


endmodule
