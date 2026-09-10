// Computer Architecture (CO2070) - Lab 07
// Design: Testbench of Integrated CPU of Simple Processor
// Author: Isuru Nawinne
`timescale 1ns/100ps
module cpu_tb;

    reg CLK, RESET;
    wire [31:0] PC;

    cpu mycpu(PC, CLK, RESET);

    initial
    begin
    
        // generate files needed to plot the waveform using GTKWave
        $dumpfile("cpu_wavedata.vcd");
		$dumpvars(0, cpu_tb);
        
        CLK = 1'b0;
        RESET = 1'b0;
        
        // Reset the CPU
       
        RESET = 1'b1;
        #10
        RESET = 1'b0;

        #10000

        $display("R0 = %d", mycpu.rf.registers[0]);
        $display("R1 = %d", mycpu.rf.registers[1]);
        $display("R2 = %d", mycpu.rf.registers[2]);
        $display("R3 = %d", mycpu.rf.registers[3]);
        $display("R5 = %d", mycpu.rf.registers[5]);

        $display("Line0: %d %d %d %d",
            mycpu.data_cache.cache_data[0][7:0],
            mycpu.data_cache.cache_data[0][15:8],
            mycpu.data_cache.cache_data[0][23:16],
            mycpu.data_cache.cache_data[0][31:24]);

        $display("Line1: %d %d %d %d",
            mycpu.data_cache.cache_data[1][7:0],
            mycpu.data_cache.cache_data[1][15:8],
            mycpu.data_cache.cache_data[1][23:16],
            mycpu.data_cache.cache_data[1][31:24]);

        $display("Line2: %d %d %d %d",
            mycpu.data_cache.cache_data[2][7:0],
            mycpu.data_cache.cache_data[2][15:8],
            mycpu.data_cache.cache_data[2][23:16],
            mycpu.data_cache.cache_data[2][31:24]);

        // finish simulation after some time
        #100
        $finish;
        
    end
    
    // clock signal generation
    always
        #4 CLK = ~CLK;
        

endmodule