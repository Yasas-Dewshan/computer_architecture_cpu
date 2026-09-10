module shift_module(

    // Value to be shifted
    input [7:0] DATA1,

    // Shift amount
    input [7:0] DATA2,

    // 0 = Left
    // 1 = Right
    // Control signal DIRECTION needs to be used for using the same module for both shifting 
    input DIRECTION,
    
    // ALU Result 
    output reg [7:0] RESULT
);

    integer i, j;
    reg [7:0] temp;

    always @(*) begin

        temp = DATA1;

        // SHIFT AMOUNT LOOP
        for (i = 0; i < DATA2; i = i + 1) begin

            // Which loops needs to be run is decided by direction value


            // Left
            if (DIRECTION == 1'b0) begin
                
                for (j = 7; j > 0; j = j - 1)
                    temp[j] = temp[j-1];

                temp[0] = 1'b0;
            end



            // Right
            else begin
                
                for (j = 0; j < 7; j = j + 1)
                    temp[j] = temp[j+1];

                temp[7] = 1'b0;
            end

        end


        // ALU result
        RESULT = temp;

    end

endmodule