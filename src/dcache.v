/*
Module  : Data Cache 
Author  : Isuru Nawinne, Kisaru Liyanage
Date    : 25/05/2020

Description	:

This file presents a skeleton implementation of the cache controller using a Finite State Machine model. Note that this code is not complete.
*/
`timescale 1ns/100ps
module dcache(

    // Cache control signals
    input clock,
    input reset,

    input read,
    input write,
    input [7:0] address,
    input [7:0] writedata,

    output reg [7:0] readdata,
    output reg busywait,



    // Memory control signals
    output reg mem_read,
    output reg mem_write,
    output reg [5:0] mem_address,
    output reg [31:0] mem_writedata,
    input [31:0] mem_readdata,
    input mem_busywait
);
    
    /*
    Combinational part for indexing, tag comparison for hit deciding, etc.
    */

    data_memory data_mem(
        .clock(clock),
        .reset(reset),
        .read(mem_read),
        .write(mem_write),
        .address(mem_address),
        .writedata(mem_writedata),
        .readdata(mem_readdata),
        .busywait(mem_busywait)
    );

    // CACHE

    // 8 cache lines with 32 bit blocks
    reg [31:0] cache_data [7:0]; 

    // 3 bit tag for each line
    reg [2:0]  cache_tag  [7:0];

    // Valid bit and dirty bit
    reg        valid_bit  [7:0];   
    reg        dirty_bit  [7:0];  

    integer i;






    // Address Decoding
    wire [2:0] tag;
    wire [2:0] index;
    wire [1:0] offset;


    // Extracting tag index and offset form memory address coming from cpu
    assign tag    = address[7:5];
    assign index  = address[4:2];
    assign offset = address[1:0];

    // Indexed cache line values with a 1 unit delay
    wire [31:0] indexed_data;
    wire [2:0] indexed_tag;
    wire indexed_valid;
    wire indexed_dirty;

    assign #1 indexed_data  = cache_data[index];
    assign #1 indexed_tag   = cache_tag[index];
    assign #1 indexed_valid = valid_bit[index];
    assign #1 indexed_dirty = dirty_bit[index];

    // Cache hit detection
    wire hit;
    wire dirty;

    // Hit signal indicates valid bit AND tag = 1 
    assign #0.9 hit = indexed_valid && (indexed_tag == tag);

    // Dirty bit used for write back policy
    assign dirty = indexed_dirty;






    // Read hit logic
    // Parallet word selection
    reg [7:0] selected_word;
    always @(*)
    begin
        #1;
        case(offset)


            2'b00: selected_word = indexed_data[7:0];
            2'b01: selected_word = indexed_data[15:8];
            2'b10: selected_word = indexed_data[23:16];
            2'b11: selected_word = indexed_data[31:24];


        endcase
    end

    // If the operation is read and cache is Hit, send the selected word to readdata, else 0
    always @(*)
    begin
        // Default readdata value set to 0
        readdata = 8'b0;


        // If the operation is read and cache is Hit Load the relevent block to readdata using the offset value
        if(read && hit)

        begin
            readdata = selected_word;
        end

    end





    // Write hit logic
    always @(posedge clock)
    begin

        // Same as read hit but the relevent block gets loaded to writedata
        if(write && hit)
        begin

        
            case(offset)
                2'b00: cache_data[index][7:0]   <= #1 writedata;
                2'b01: cache_data[index][15:8]  <= #1 writedata;
                2'b10: cache_data[index][23:16] <= #1 writedata;
                2'b11: cache_data[index][31:24] <= #1 writedata;
            endcase


            // Make the dirty bit 1 to show the inconsistency with memory
            dirty_bit[index] <= #1 1'b1;
        end
    end







    /* Cache Controller FSM Start */
    
    // CACHE control signals

    // Cache waiting for CPU req
    parameter IDLE = 3'b000;

    // Cache is reading from memory
    parameter MEM_READ = 3'b001;

    // Cache is writing to memory
    parameter MEM_WRITE = 3'b010;

    // Cache got the value from memory and updating
    parameter CACHE_UPDATE = 3'b011;


    // FSM states
    reg [2:0] state, next_state;

    // This saves write signal for the cache for writeback policy
    reg pending_write;

    // This block is used for storing the block fetched from memory
    reg [31:0] new_block;



    // This is used to save whether the operation is a write 
    always @(posedge clock)
    begin

        // If cache is free and the signal is write but cache is not hit the block needs to be later written to memory
        if(state == IDLE && write && !hit)
            pending_write <= 1'b1;

        
        else if(state == CACHE_UPDATE)
            pending_write <= 1'b0;
    end






    // Next state logic
    // Below all logic happens with a cache miss
    always @(*)
    begin
        case(state)

            IDLE:
            begin

                // IN IDLE state for either read or a write
                if((read || write) && !hit)

                    begin

                        // If memory is outdated cache needs to write to memory
                        if(dirty)
                            next_state = MEM_WRITE;

                        // Else cache need to read from the memory
                        else
                            next_state = MEM_READ;
                    end

                // For no CPU req stay on IDLE
                else
                    next_state = IDLE;


            end



            MEM_WRITE:
            begin

                // If the memory is busy stay on MEM WRITE
                if(mem_busywait)
                    next_state = MEM_WRITE;

                // If memory is free go to read state
                else
                    next_state = MEM_READ;
            end




            MEM_READ:
            begin

                // If the memory is busy stay on MEM READ
                if(mem_busywait)
                    next_state = MEM_READ;

                // Else go to CAHCE UPDATE
                else
                    next_state = CACHE_UPDATE;
            end





            CACHE_UPDATE:

            begin
                // Go to initial state
                next_state = IDLE;
            end

            default:
                next_state = IDLE;

        endcase
    end



    // Output logic
    always @(*)
    begin

        // Default memory control signals
        mem_read = 0;
        mem_write = 0;
        mem_address = 6'd0;
        mem_writedata = 32'd0;
        busywait = 0;

        case(state)

            IDLE:
            // When CPU is requesting make busywait 1
            begin
                if((read || write) && !hit)
                    busywait = 1;
            end




            MEM_WRITE:
            // Set the control signals for memory writing
            begin
                mem_write = 1;
                busywait = 1;
                mem_address = {cache_tag[index], index};
                mem_writedata = cache_data[index];
            end




            MEM_READ:
            // Set the signals for memory reading
            begin
                mem_read = 1;
                busywait = 1;
                mem_address = {tag,index};
            end



            CACHE_UPDATE:

            begin
                busywait = 1;
            end

        endcase
    end

    // State transitioning 
    always @(posedge clock or posedge reset)
    begin
        if(reset)
        begin
            state <= IDLE;
            pending_write <= 1'b0;

            // Clear all cache lines
            for(i = 0; i < 8; i = i + 1)
            begin
                valid_bit[i] <= 1'b0;
                dirty_bit[i] <= 1'b0;
                cache_tag[i] <= 3'b000;
                cache_data[i] <= 32'b0;
            end
        end
        else

        begin
            state <= next_state;
        end
    end




    always @(posedge clock)
    begin
        if(state == CACHE_UPDATE)
        begin
            // Load the readdata block to temp block
            new_block = mem_readdata;


            // If there is a pending write load the temp block values to write data using the offset
            if(pending_write)
                begin
                    case(offset)
                        2'b00: new_block[7:0]   = writedata;
                        2'b01: new_block[15:8]  = writedata;
                        2'b10: new_block[23:16] = writedata;
                        2'b11: new_block[31:24] = writedata;
                    endcase

                    // Memory is inconsistent
                    dirty_bit[index] <= 1'b1;

                end


            else

                begin
                    dirty_bit[index] <= 1'b0;
                end

            // Write the featched block from memory to cache
            #1;
            cache_data[index] <= new_block;
            cache_tag[index] <= tag;
            valid_bit[index] <= 1'b1;


        end
    end
    /* Cache Controller FSM End */

endmodule