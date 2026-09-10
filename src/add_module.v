`timescale 1ns/100ps
module add_module(DATA1, DATA2, RESULT);

    // First num
    input [7:0] DATA1;
    
    // Second num
    input [7:0] DATA2;

    // Sum
    output [7:0] RESULT;

    // RESULT becomes the sum of 2 number after 2 units of time
    assign #2 RESULT = DATA1 + DATA2;

endmodule
