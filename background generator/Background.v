// Clears the VGA frame buffer on startup or reset by writing white (0xFFFFFF) to all 19,200 virtual pixels.
// It takes in the clock and reset, and outputs the memory address, pixel color data, and write enable signal.
module Background (
    input  wire        clk,
    input  wire        rst,
    output reg  [14:0] mem_address,
    output reg  [23:0] mem_data,
    output reg         write_pixel
);

    localparam MEMORY_SIZE = 15'd19200; // 160 * 120 virtual pixels

	 //setting up state register and the four states for writing
    reg [1:0] state;
    localparam STATE_SETUP = 2'd0,
               STATE_PULSE = 2'd1,
               STATE_HOLD  = 2'd2,
               STATE_DONE  = 2'd3;
	
	 //loops through every pixel on reset and sets write_pixel to high for each pixel used
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            state       <= STATE_SETUP;
            mem_address <= 15'd0;
            mem_data    <= 24'hFFFFFF;
            write_pixel <= 1'b0;
        end else begin
            case (state)
                // Step 1: Address & data settle with wren = 0
                STATE_SETUP: begin
                    write_pixel <= 1'b0;
                    if (mem_address < MEMORY_SIZE) begin
                        mem_data <= 24'hFFFFFF;
                        state    <= STATE_PULSE;
                    end else begin
                        state    <= STATE_DONE;
                    end
                end

                // Step 2: Address & data stay frozen while wren = 1 latches on posedge clk
                STATE_PULSE: begin
                    write_pixel <= 1'b1;
                    state       <= STATE_HOLD;
                end

                // Step 3: Drop wren = 0 BEFORE incrementing address
                STATE_HOLD: begin
                    write_pixel <= 1'b0;
                    mem_address <= mem_address + 15'd1;
                    state       <= STATE_SETUP;
                end

                // Step 4: Finished all 19,200 words; leave RAM free for vga_frame_driver
                STATE_DONE: begin
                    write_pixel <= 1'b0;
                end

                default: state <= STATE_SETUP;
            endcase
        end
    end

endmodule