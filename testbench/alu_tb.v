`timescale 1ns/100ps
module alu_tb;

    reg [7:0] DATA1;
    reg [7:0] DATA2;
    reg [2:0] SELECT;

    wire [7:0] RESULT;
    wire ZERO;

    alu myalu(
        .DATA1(DATA1),
        .DATA2(DATA2),
        .SELECT(SELECT),
        .RESULT(RESULT),
        .ZERO(ZERO)
    );

    initial begin
        
        $dumpfile("alu_wave.vcd");
        $dumpvars(0, alu_tb);

        

        // // Foward
        // DATA1 = 8'b00000000;
        // DATA2 = 8'b00001000;
        // SELECT = 3'b000;
        // #10;

        // // Add
        // DATA1 = 8'b00000101;
        // DATA2 = 8'b00000011;
        // SELECT = 3'b001;
        // #10;

        // // And
        // DATA1 = 8'b10000001;
        // DATA2 = 8'b00000001;
        // SELECT = 3'b010;
        // #10;

        // // Or
        // DATA1 = 8'b10000011;
        // DATA2 = 8'b00000001;
        // SELECT = 3'b011;
        // #10;

        // // Invalid
        // SELECT = 3'b111;
        // #10;

        // beq true
        DATA1 = 8'd15;
        DATA2 = 8'd15;
        SELECT = 3'b001;
        #10;

        // beq false
        DATA1 = 8'd15;
        DATA2 = 8'd16;
        SELECT = 3'b001;
        #10;

        $finish;
    end

endmodule