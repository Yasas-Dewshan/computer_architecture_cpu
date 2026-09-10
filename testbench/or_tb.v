module or_tb;

    reg [7:0] DATA1;
    reg [7:0] DATA2;
    wire [7:0] RESULT;

    or_module myor(DATA1, DATA2, RESULT);

    initial begin

        $monitor("Time=%0d DATA1=%b DATA2=%b RESULT=%b",
                 $time, DATA1, DATA2, RESULT);

        DATA1 = 8'b11110000;
        DATA2 = 8'b00001111;
        #5;

        DATA1 = 8'b00000000;
        DATA2 = 8'b11110000;
        #5;

        DATA1 = 8'b11110000;
        DATA2 = 8'b00001111;
        #5;

    end

endmodule