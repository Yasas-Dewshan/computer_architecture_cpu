module shift_right_module(

    // Register value
    input [7:0] DATA,

    // Shift amount
    input [7:0] SHIFT,
    
    // Shifted output
    output reg [7:0] RESULT
);

integer i;

always @(*) 

    begin

        RESULT = 8'b00000000;

        // Go on a loop same as left shift but in reverse and insert the shifted bits to RESULT

        for (i = 0; i < 8; i = i + 1) 
        
            begin
                if (i >= SHIFT)
                    RESULT[i - SHIFT] = DATA[i];
            end
    end

endmodule