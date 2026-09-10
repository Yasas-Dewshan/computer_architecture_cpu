module add_tb;

    // Create memory for input
    reg [7:0] DATA1;
    reg [7:0] DATA2;

    // Output
    wire [7:0] RESULT;

    // Build the add block
    add_module myadd(DATA1, DATA2, RESULT);

    initial begin
        
        // Checking
        $monitor("Time=%0d DATA1=%b DATA2=%b RESULT=%d",
                  $time, DATA1, DATA2, RESULT);

        //  Test data
        DATA1 = 8'b00000001;
        DATA2 = 8'b00000001;
        #5;

        DATA1 = 8'b00000101;
        DATA2 = 8'b01000011;
        #5;

        DATA1 = 8'b11111111;
        DATA2 = 8'b00000001;
        #5;

        DATA1 = 8'b10101010;
        DATA2 = 8'b01010101;
        #5;


    end

endmodule