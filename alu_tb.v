module alu_tb;

    reg [7:0] DATA1;
    reg [7:0] DATA2;
    reg [2:0] SELECT;
    reg DIRECTION;

    wire [7:0] RESULT;
    wire ZERO;

    alu myalu(
        .DATA1(DATA1),
        .DATA2(DATA2),
        .SELECT(SELECT),
        .DIRECTION(DIRECTION),
        .RESULT(RESULT),
        .ZERO(ZERO)
    );

    initial begin
        
        $dumpfile("alu_wave.vcd");
        $dumpvars(0, alu_tb);

        $monitor("Time=%0d SELECT=%b DATA1=%b DATA2=%b RESULT=%b ZERO=%b",
                  $time, SELECT, DATA1, DATA2, RESULT, ZERO);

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

        // // beq true
        // DATA1 = 8'd15;
        // DATA2 = 8'd15;
        // SELECT = 3'b001;
        // #10;

        // // beq false
        // DATA1 = 8'd15;
        // DATA2 = 8'd16;
        // SELECT = 3'b001;
        // #10;


        // // bne TRUE 
        // DATA1 = 8'd10;
        // DATA2 = 8'd20;
        // SELECT = 3'b001; 
        // #10;

        // // bne FALSE 
        // DATA1 = 8'd15;
        // DATA2 = 8'd15;
        // SELECT = 3'b001;
        // #10;


        // // SLL
        // DATA1 = 8'b00010110;
        // DATA2 = 8'd2;
        // SELECT = 3'b100;
        // DIRECTION = 1'b0;
        // #10;


        // // SRL 
        // DATA1 = 8'b00010110;
        // DATA2 = 8'd2;
        // SELECT = 3'b100;
        // DIRECTION = 1'b1;
        // #10;

        // // mul
        // DATA1 = 8'd5;
        // DATA2 = 8'd3;
        // SELECT = 3'b110;
        // #10;

        // // mul2
        // DATA1 = 8'd0;
        // DATA2 = 8'd99;
        // SELECT = 3'b110;
        // #10;

        // // sra1
        // DATA1 = 8'b10010000;
        // DATA2 = 8'd2;
        // SELECT = 3'b111;
        // #10;

        // // sra2 positive
        // DATA1 = 8'b01100000;
        // DATA2 = 8'd2;
        // SELECT = 3'b110;
        // #10;


        // ror 1
        DATA1 = 8'b10010110;
        DATA2 = 8'd1;
        SELECT = 3'b101;
        #10;

        // ror 2
        DATA1 = 8'b10010110;
        DATA2 = 8'd2;
        SELECT = 3'b101;
        #10;

        $finish;
    end

endmodule