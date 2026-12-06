
module vga_driver_to_frame_buf (
    //////////// CLOCK //////////
    input  wire       CLOCK_50,

    //////////// SEG7 //////////
    output wire [6:0] HEX0,
    output wire [6:0] HEX1,
    output wire [6:0] HEX2,
    output wire [6:0] HEX3,

    //////////// KEY & SW //////////
    input  wire [3:0] KEY,
    input  wire [9:0] SW,           // SW[0] = Active-high reset, SW[1] = Flip Mario left/right

    //////////// LED //////////
    output wire [9:0] LEDR,

    //////////// VGA //////////
    output wire       VGA_BLANK_N,
    output wire [7:0] VGA_B,
    output wire       VGA_CLK,
    output wire [7:0] VGA_G,
    output wire       VGA_HS,
    output wire [7:0] VGA_R,
    output wire       VGA_SYNC_N,
    output wire       VGA_VS
);

    // Turn off 7-segment displays (active-low on DE1-SoC)
    assign HEX0 = 7'h7F;
    assign HEX1 = 7'h7F;
    assign HEX2 = 7'h7F;
    assign HEX3 = 7'h7F;
    assign LEDR = 10'd0;

    wire clk = CLOCK_50;
    wire rst = ~SW[9];

    // =========================================================================
    // 1. INSTANTIATE PROVIDED VGA DRIVER
    // =========================================================================
    wire active_pixels;
    wire frame_done;
    wire [9:0] xPixel;
    wire [9:0] yPixel;

    vga_driver u_vga (
        .clk (clk),
        .rst (rst),
        .vga_clk (VGA_CLK),
        .hsync (VGA_HS),
        .vsync (VGA_VS),
        .active_pixels (active_pixels),
        .frame_done (frame_done),
        .xPixel (xPixel),
        .yPixel (yPixel),
        .VGA_BLANK_N (VGA_BLANK_N),
        .VGA_SYNC_N (VGA_SYNC_N)
    );
	 
	 // =========================================================================
    // 2. GENERATE A FRAME TICK ONCE PER 60Hz
    // =========================================================================
	 reg frame_done_check;
	 always @(posedge clk or negedge rst) begin
		if (!rst)
			frame_done_check <= 1'b0;
		else
			frame_done_check <= frame_done;
	end
	wire frame_tick = frame_done && !frame_done_check;

	 // =========================================================================
    // 2. INSTATIATE THE MARIO MOVEMENT MODULE
    // =========================================================================	
		
		wire [8:0] mario_x;
		wire [7:0] mario_y;
		wire left;
		wire [2:0] frame;
		
		movement_fsm movement( .clk(clk), .rst(rst), .frame_tick(frame_tick), .KEY(KEY[2:0]), .mario_x(mario_x), .mario_y(mario_y), .left(left), .frame(frame));
		
		 wire [8:0] goomba_x;
		 wire [7:0] goomba_y;
		 wire       walk_flip;

		 enemy_movement_fsm u_goomba (
			  .clk        (clk),
			  .rst        (rst),
			  .frame_tick (frame_tick),
			  .goomba_x   (goomba_x),
			  .goomba_y   (goomba_y),
			  .walk_flip  (walk_flip)
		 );

    // =========================================================================
    // 2. STATIC MARIO COORDINATES (320x240 Logical Screen)
    // =========================================================================
    wire [8:0] log_x = xPixel[9:1];
    wire [7:0] log_y = yPixel[8:1];

    wire in_box = ({1'b0, log_x} >= {1'b0, mario_x}) &&
                  ({1'b0, log_x} <  {1'b0, mario_x} + 10'd16) &&
                  ({1'b0, log_y} >= {1'b0, mario_y}) &&
                  ({1'b0, log_y} <  {1'b0, mario_y} + 9'd16);

    wire [3:0] rel_x = log_x[3:0] - mario_x[3:0];
    wire [3:0] rel_y = log_y[3:0] - mario_y[3:0];
    wire [3:0] rom_x = left ? ~rel_x : rel_x;
	 
	 
	 wire in_goomba_box = ({1'b0, log_x} >= {1'b0, goomba_x}) &&
                         ({1'b0, log_x} <  {1'b0, goomba_x} + 10'd16) &&
                         ({1'b0, log_y} >= {1'b0, goomba_y}) &&
                         ({1'b0, log_y} <  {1'b0, goomba_y} + 9'd16);

    wire [3:0] g_rel_x = log_x[3:0] - goomba_x[3:0];
    wire [3:0] g_rel_y = log_y[3:0] - goomba_y[3:0];
    wire [3:0] g_rom_x = walk_flip ? ~g_rel_x : g_rel_x;

    // =========================================================================
    // 3. INLINE SPRITE ROM LOOKUP
    // =========================================================================
    wire [3:0] mario_color;
    mario_sprite_rom_inline u_mario_rom (
        .frame_id (left),
        .row (rel_y),
        .col (rom_x),
        .color_idx (mario_color)
    );
	 
	 wire [3:0] goomba_color;
    goomba_sprite_rom u_goomba_rom (
        .row       (g_rel_y),
        .col       (g_rom_x),
        .color_id (goomba_color)
    );

    // =========================================================================
    // 4. LAYER COMPOSITOR & RGB PALETTE
    // =========================================================================
	 
	 wire draw_mario  = in_box && (mario_color != 4'h0);
    wire draw_goomba = in_goomba_box && (goomba_color != 4'h0);
    wire [3:0] bg_color = (log_y >= 8'd208) ? 4'h4 : 4'h0;

    wire [3:0] final_color = draw_mario  ? mario_color  :
                             draw_goomba ? goomba_color :
                                           bg_color;

    reg [23:0] rgb_out;
    always @(*) begin
        if (!active_pixels) begin
            rgb_out = 24'h000000;
        end else begin
            case (final_color)
                4'h0: rgb_out = 24'h5C94FC; // SMB Sky Blue
                4'h1: rgb_out = 24'hD82800; // Mario Red
                4'h2: rgb_out = 24'hFC9838; // Skin / Peach
                4'h3: rgb_out = 24'h887000; // Hair / Boots Brown
                4'h4: rgb_out = 24'hC84C0C; // Ground Brown
                default: rgb_out = 24'h5C94FC;
            endcase
        end
    end

    assign VGA_R = rgb_out[23:16];
    assign VGA_G = rgb_out[15:8];
    assign VGA_B = rgb_out[7:0];

endmodule
