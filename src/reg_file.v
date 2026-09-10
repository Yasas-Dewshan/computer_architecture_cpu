`timescale 1ns/100ps
module reg_file(
    input [7:0] WRITEDATA,          // Data you need store into the register
    output reg [7:0] REGOUT1,       // Value of register selected by READREG1
    output reg [7:0] REGOUT2,       // Value of register selected by READREG2
    input [2:0] WRITEREG,           // Register to write into
    input [2:0] READREG1,           // Select first read register
    input [2:0] READREG2,           // Select second read register
    input WRITEENABLE,              // Enable signal to write into register
    input CLK,                      // Clock signal
    input RESET                     // CLear all registers
);

    // 8 registers each 8-bit
    reg [7:0] registers [7:0];

    // Each register as a wire to check whats stored in them
    wire [7:0] r0 = registers[0];
    wire [7:0] r1 = registers[1];
    wire [7:0] r2 = registers[2];
    wire [7:0] r3 = registers[3];
    wire [7:0] r4 = registers[4];
    wire [7:0] r5 = registers[5];
    wire [7:0] r6 = registers[6];
    wire [7:0] r7 = registers[7];

    integer i;

    // ASYNCHRONOUS READ with #2 delay
    always @(*) begin

        #2
        REGOUT1 = registers[READREG1];
        REGOUT2 = registers[READREG2];
    end

    // SYNCHRONOUS WRITE and RESET with clock
    always @(posedge CLK) begin

        // RESET all registers
        if (RESET == 1'b1) begin
            // Loop and set all register to 0
            #1
            for (i = 0; i < 8; i = i + 1) begin
                registers[i] <= 8'd0;
            end
        end

        // If writeenable is 1 then write
        else if (WRITEENABLE == 1'b1) begin
            #1 registers[WRITEREG] <= WRITEDATA;
        end

    end

endmodule