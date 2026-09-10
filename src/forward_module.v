`timescale 1ns/100ps
module forward_module(DATA2, RESULT);

    // Reading the 8 bit input
    input [7:0] DATA2;

    // 8 bit output
    output [7:0] RESULT;

    // RESULT will get DATA2 after 1 unit time
    assign #1 RESULT = DATA2;

endmodule