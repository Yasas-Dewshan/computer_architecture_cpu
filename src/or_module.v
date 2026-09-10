`timescale 1ns/100ps
module or_module(DATA1, DATA2, RESULT);

    // Inputs
    input [7:0] DATA1;
    input [7:0] DATA2;

    output [7:0] RESULT;

    // Do bitwise OR after 1 time unit and put the output to result
    assign #1 RESULT = DATA1 | DATA2;
    
endmodule