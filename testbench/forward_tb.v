module forward_tb;

    // Input
    reg [7:0] DATA2;

    // Output
    wire [7:0] RESULT;

    // Creating the block
    forward_module myforward(DATA2, RESULT);

    initial begin

        // Checking
        $monitor("Time=%0d DATA2=%b RESULT=%b",
              $time, DATA2, RESULT);
        
        // Test data
        DATA2 = 8'b0000_0001;
        #5; // Wait time
        
        DATA2 = 8'b0000_0101;
        #5;
        
        DATA2 = 8'b0001_0101;
        #5;
        
        DATA2 = 8'b0101_0101;
        #5;

    end

endmodule