`timescale 1ns/100ps
module instruction_cache(

    // Cache control signals
    input clock,
    input read,
    input [9:0] address,

    output reg [31:0] instword,
    output reg busywait
);

    // Internal signals to talk to the instruction memory
    reg mem_read;
    reg [5:0] mem_address;
    wire [127:0] mem_readinst;
    wire mem_busywait;

    instruction_memory imem(
        .clock(clock),
        .read(mem_read),
        .address(mem_address),
        .readinst(mem_readinst),
        .busywait(mem_busywait)
    );


    // CACHE

    // 8 cache lines with 128 bit blocks
    reg [127:0] cache_data [7:0];

    // 3 bit tag for each line
    reg [2:0] cache_tag  [7:0];

    // Valid bit
    reg valid_bit [7:0];

    integer i;


    // Address Decoding
    wire [2:0] tag;
    wire [2:0] index;
    wire [1:0] offset;

    // Address decoding is similar to data cache
    assign tag = address[9:7];
    assign index = address[6:4];
    assign offset = address[3:2];

    // Indexed cache line values with a 1 unit delay
    wire [127:0] indexed_data;
    wire [2:0] indexed_tag;
    wire indexed_valid;

    assign #1 indexed_data = cache_data[index];
    assign #1 indexed_tag = cache_tag[index];
    assign #1 indexed_valid = valid_bit[index];

    // Cache hit detection 0.9 units after indexing resolves
    // This happens parallely to word selection
    wire hit;
    assign #0.9 hit = indexed_valid && (indexed_tag == tag);


    // Read hit logic
    // Parallel word selection
    reg [31:0] selected_word;


    always @(*)
    begin
        #1;
        case(offset)
            2'b00: selected_word = indexed_data[31:0];
            2'b01: selected_word = indexed_data[63:32];
            2'b10: selected_word = indexed_data[95:64];
            2'b11: selected_word = indexed_data[127:96];
        endcase
    end

    // If read and hit send the selected word to instword else 0

    always @(*)
    begin
        instword = 32'b0;
        if(read && hit)
        begin
            instword = selected_word;
        end
    end


    /* Cache Controller FSM Start */

    // Cache waiting for CPU req
    parameter IDLE = 2'b00;

    // Cache is reading from memory
    parameter MEM_READ = 2'b01;

    // Cache got the value from memory and is updating
    parameter CACHE_UPDATE = 2'b10;

    reg [1:0] state, next_state;


    // Next state logic
    always @(*)
    begin
        case(state)

            IDLE:
            begin
                // On a miss go fetch the block from ins memory
                if(read && !hit)
                    next_state = MEM_READ;
                else
                    next_state = IDLE;
            end

            MEM_READ:
            begin
                // Stall until the instruction memory fetch finishes
                if(mem_busywait)
                    next_state = MEM_READ;
                else
                    next_state = CACHE_UPDATE;
            end

            CACHE_UPDATE:
            begin
                // One cycle to write the fetched block into the cache
                // Then go back
                next_state = IDLE;
            end

            default:
                next_state = IDLE;

        endcase
    end





    // Output logic
    always @(*)
    begin

        // Defaults
        mem_read    = 0;
        mem_address = 6'd0;
        busywait    = 0;

        case(state)

            IDLE:

            // On readmiss make busywait 1 until instruction fetch
            begin
                if(read && !hit)
                    busywait = 1;
            end

            MEM_READ:

            // fetching stage
            begin
                mem_read = 1;
                busywait = 1;
                mem_address = {tag, index};
            end

            CACHE_UPDATE:
            begin
                busywait = 1;
            end

        endcase
    end


    // State transitioning
    always @(posedge clock)
    begin
        state <= next_state;
    end


    // Writing the fetched block into the cache
    always @(posedge clock)
    begin
        if(state == MEM_READ && !mem_busywait)
        begin
            // Write the fetched block from memory to cache
            cache_data[index] <= #1 mem_readinst;
            cache_tag[index]  <= #1 tag;
            valid_bit[index]  <= #1 1'b1;
        end
    end

    /* Cache Controller FSM End */


    // Initialization all cache lines start invalid
    initial
    begin
        state = IDLE;
        for(i = 0; i < 8; i = i + 1)
        begin
            valid_bit[i] = 1'b0;
        end
    end

endmodule