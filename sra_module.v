module sra_module(

    // Register 1 value
    input [7:0] DATA1,

    // Value to be shifted
    input [7:0] DATA2,

    // Arithmatic output
    output reg [7:0] RESULT
);

    integer i, j;

    // Sign bit is protected as sra doesnt change the sign
    reg sign_bit;

    // Temp to hold the computed value
    reg [7:0] temp;

    always @(*) begin

        // Load the reg value and preserve the sign bit
        temp = DATA1;
        sign_bit = DATA1[7];

        // Loop runs data2 times shifting right the exact times
        for(i = 0; i < DATA2; i = i + 1) begin


            // Loops over temp and move every bit to right by one
            for(j = 0; j < 7; j = j + 1)

                temp[j] = temp[j+1];

            // Loop only provides the rightmost 7  bits and we have to add the sign bit again before going to next shift
            temp[7] = sign_bit;
        end


        // ALU result
        RESULT = temp;

    end

endmodule