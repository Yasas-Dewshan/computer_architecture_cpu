module mul_module(

    // Multiplicand
    input [7:0] DATA1,

    // Multiplier
    input [7:0] DATA2,

    // Output
    output reg [7:0] RESULT
);


// Integer for the loop
integer i;

// 16 bits need to be used as DATA1 and DATA2 are each 8 bits and the product can be 16 in worst case

// Temp value
reg [15:0] temp;

// Manual shifted value
reg [15:0] shifted;



// This uses the same method for multiplying by shifting left and right method
always @(*) 

    begin

        temp = 0;

        for (i = 0; i < 8; i = i + 1) 

            begin

                // This modifies the bits in shifted reg according to the value of i like a manual shifting operation
                case (i)
                    0: shifted = {8'b00000000, DATA1};
                    1: shifted = {7'b0000000, DATA1, 1'b0};
                    2: shifted = {6'b000000, DATA1, 2'b00};
                    3: shifted = {5'b00000, DATA1, 3'b000};
                    4: shifted = {4'b0000, DATA1, 4'b0000};
                    5: shifted = {3'b000, DATA1, 5'b00000};
                    6: shifted = {2'b00,DATA1, 6'b000000};
                    7: shifted = {1'b0, DATA1, 7'b0000000};
                endcase

                if (DATA2[i] == 1'b1)
                    temp = temp + shifted;
            end

        // Move the product to RESULT
        RESULT = temp[7:0];

    end

endmodule