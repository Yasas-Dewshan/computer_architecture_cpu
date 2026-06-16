module ror_module(

    // Value to be roatated
    input [7:0] DATA1,

    // Positions to rotate
    input [7:0] DATA2,

    // Final output
    output reg [7:0] RESULT
);

    integer i;

    // Uses temp for bit storing 
    reg [7:0] temp;

    always @(*) begin
        temp = DATA1;

        // DATA2 number of rotations
        for (i = 0; i < DATA2; i = i + 1) begin

            // modify temp move LSB to front in each iteration
            temp = {temp[0], temp[7:1]};
        end


        // ALU result
        RESULT = temp;


    end

endmodule