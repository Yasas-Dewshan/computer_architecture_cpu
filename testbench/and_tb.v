module and_tb;

    // Inputs
    reg [7:0] DATA1;
    reg [7:0] DATA2;

    wire [7:0] RESULT;

    and_module myand(DATA1, DATA2, RESULT);

    initial begin

        $monitor("Time=%0d DATA1=%b DATA2=%b RESULT=%b",
                  $time, DATA1, DATA2, RESULT);

        DATA1 = 8'b10101010;
        DATA2 = 8'b11001100;
        #5;

        DATA1 = 8'b11111111;
        DATA2 = 8'b00001111;
        #5;

        DATA1 = 8'b11110000;
        DATA2 = 8'b10101010;
        #5;

    end

endmodule