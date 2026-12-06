module vga_driver_to_frame_buf	(
    	//////////// ADC //////////
	//output		          		ADC_CONVST,
	//output		          		ADC_DIN,
	//input 		          		ADC_DOUT,
	//output		          		ADC_SCLK,

	//////////// Audio //////////
	//input 		          		AUD_ADCDAT,
	//inout 		          		AUD_ADCLRCK,
	//inout 		          		AUD_BCLK,
	//output		          		AUD_DACDAT,
	//inout 		          		AUD_DACLRCK,
	//output		          		AUD_XCK,

	//////////// CLOCK //////////
	//input 		          		CLOCK2_50,
	//input 		          		CLOCK3_50,
	//input 		          		CLOCK4_50,
	input 		          		CLOCK_50,

	//////////// SDRAM //////////
	//output		    [12:0]		DRAM_ADDR,
	//output		     [1:0]		DRAM_BA,
	//output		          		DRAM_CAS_N,
	//output		          		DRAM_CKE,
	//output		          		DRAM_CLK,
	//output		          		DRAM_CS_N,
	//inout 		    [15:0]		DRAM_DQ,
	//output		          		DRAM_LDQM,
	//output		          		DRAM_RAS_N,
	//output		          		DRAM_UDQM,
	//output		          		DRAM_WE_N,

	//////////// I2C for Audio and Video-In //////////
	//output		          		FPGA_I2C_SCLK,
	//inout 		          		FPGA_I2C_SDAT,

	//////////// SEG7 //////////
	output		     [6:0]		HEX0,
	output		     [6:0]		HEX1,
	output		     [6:0]		HEX2,
	output		     [6:0]		HEX3,
	//output		     [6:0]		HEX4,
	//output		     [6:0]		HEX5,

	//////////// IR //////////
	//input 		          		IRDA_RXD,
	//output		          		IRDA_TXD,

	//////////// KEY //////////
	input 		     [3:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// PS2 //////////
	//inout 		          		PS2_CLK,
	//inout 		          		PS2_CLK2,
	//inout 		          		PS2_DAT,
	//inout 		          		PS2_DAT2,

	//////////// SW //////////
	input 		     [9:0]		SW,

	//////////// Video-In //////////
	//input 		          		TD_CLK27,
	//input 		     [7:0]		TD_DATA,
	//input 		          		TD_HS,
	//output		          		TD_RESET_N,
	//input 		          		TD_VS,

	//////////// VGA //////////
	output		          		VGA_BLANK_N,
	output		     [7:0]		VGA_B,
	output		          		VGA_CLK,
	output		     [7:0]		VGA_G,
	output		          		VGA_HS,
	output		     [7:0]		VGA_R,
	output		          		VGA_SYNC_N,
	output		          		VGA_VS

	//////////// GPIO_0, GPIO_0 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_0,

	//////////// GPIO_1, GPIO_1 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_1

);

// Turn off all displays.
assign	HEX0		=	7'h00;
assign	HEX1		=	7'h00;
assign	HEX2		=	7'h00;
assign	HEX3		=	7'h00;

// DONE STANDARD PORT DECLARATION ABOVE
/* HANDLE SIGNALS FOR CIRCUIT */
wire clk;
wire rst;

assign clk = CLOCK_50;
assign rst = ~SW[9];

wire [9:0]SW_db;

debounce_switches db(
.clk(clk),
.rst(rst),
.SW(SW), 
.SW_db(SW_db)
);

// VGA DRIVER
wire active_pixels; // is on when we're in the active draw space
wire frame_done;
wire [9:0]x; // current x
wire [9:0]y; // current y - 10 bits = 1024 ... a little bit more than we need

/* the 3 signals to set to write to the picture */
reg [14:0] the_vga_draw_frame_write_mem_address;
reg [23:0] the_vga_draw_frame_write_mem_data;
reg the_vga_draw_frame_write_a_pixel;

wire [14:0] bg_mem_address;
wire [23:0] bg_mem_data;
wire bg_write_pixel;

Background bg_inst (
	.clk (clk),
	.rst (rst),
	.mem_address (bg_mem_address),
	.mem_data (bg_mem_data),
	.write_pixel (bg_write_pixel)
);

/* This is the frame driver point that you can write to the draw_frame */
vga_frame_driver my_frame_driver(
	.clk(clk),
	.rst(rst),

	.active_pixels(active_pixels),
	.frame_done(frame_done),

	.x(x),
	.y(y),

	.VGA_BLANK_N(VGA_BLANK_N),
	.VGA_CLK(VGA_CLK),
	.VGA_HS(VGA_HS),
	.VGA_SYNC_N(VGA_SYNC_N),
	.VGA_VS(VGA_VS),
	.VGA_B(VGA_B),
	.VGA_G(VGA_G),
	.VGA_R(VGA_R),

	/* writes to the frame buf - you need to figure out how x and y or other details provide a translation */
	.the_vga_draw_frame_write_mem_address(the_vga_draw_frame_write_mem_address),
	.the_vga_draw_frame_write_mem_data(the_vga_draw_frame_write_mem_data),
	.the_vga_draw_frame_write_a_pixel(the_vga_draw_frame_write_a_pixel)
);

reg [15:0]i;
reg [7:0]S;
reg [7:0]NS;
parameter 
	START 			= 8'd0,
	// W2M is write to memory
	W2M_INIT 		= 8'd1,
	W2M_COND 		= 8'd2,
	W2M_INC 			= 8'd3,
	W2M_DONE 		= 8'd4,
	// The RFM = READ_FROM_MEMOERY reading cycles
	RFM_INIT_START = 8'd5,
	RFM_INIT_WAIT 	= 8'd6,
	RFM_DRAWING 	= 8'd7,
	ERROR 			= 8'hFF;

parameter MEMORY_SIZE = 16'd19200; // 160*120 // Number of memory spots ... highly reduced since memory is slow
parameter PIXEL_VIRTUAL_SIZE = 16'd4; // Pixels per spot - therefore 4x4 pixels are drawn per memory location

/* ACTUAL VGA RESOLUTION */
parameter VGA_WIDTH = 16'd640; 
parameter VGA_HEIGHT = 16'd480;

/* Our reduced RESOLUTION 160 by 120 needs a memory of 19,200 words each 24 bits wide */
parameter VIRTUAL_PIXEL_WIDTH = VGA_WIDTH/PIXEL_VIRTUAL_SIZE; // 160
parameter VIRTUAL_PIXEL_HEIGHT = VGA_HEIGHT/PIXEL_VIRTUAL_SIZE; // 120

localparam [7:0] MARIO_H   = 8'd16;
localparam [7:0] GOOMBA_SZ = 8'd12; // Native 12x12 virtual pixels
localparam [7:0] GROUND_VY = 8'd104;

// Symmetric Mario body bounds inside his 16x16 sprite (3px transparent margin each side)
localparam [7:0] BODY_L = 8'd3;
localparam [7:0] BODY_R = 8'd12;

// Game / Flagpole states
localparam [2:0] WIN_NONE  = 3'd0,
                 WIN_CLIMB = 3'd1,
                 WIN_SLIDE = 3'd2,
                 WIN_DONE  = 3'd3,
                 DEAD_DONE = 3'd4;

/* idx_location stores all the locations in the */
reg [14:0] idx_location;
/* !!!!!!!!!NOTE!!!!!!!
 - FLAG logic is a bad way to approach this, but I was lazy - I should implement this as an FSM for the button grabs.  */
reg flag1;
reg flag2;

// =========================================================================
// 60Hz FRAME TICK & MARIO MOVEMENT FSM
// =========================================================================
reg frame_done_check;
always @(posedge clk or negedge rst) begin
	if (!rst)
		frame_done_check <= 1'b0;
	else
		frame_done_check <= frame_done;
end
wire frame_tick = frame_done && !frame_done_check;

// Combined active-low reset: hardware reset (~SW[9]) OR post-win/death auto-reset pulse
reg  win_reset_pulse;
wire game_rst = rst && !win_reset_pulse;

wire [8:0] mario_x;
wire [7:0] mario_y;
wire left;
wire [2:0] frame;
reg  [7:0] dynamic_floor;
reg        head_bonk;

movement_fsm movement(
	.clk(clk),
	.rst(game_rst),
	.frame_tick(frame_tick),
	.KEY(KEY[2:0]),
	.floor(dynamic_floor),
	.head_bonk(head_bonk),
	.mario_x(mario_x),
	.mario_y(mario_y),
	.left(left),
	.frame(frame)
);

// =========================================================================
// HELPER: OPEN PIT GAP CHECK (Matches scenes.v ground cutouts)
// Scene 3 (3'd2): vx 88..107
// Scene 4 (3'd3): vx 20..39
// Scene 6 (3'd5): vx 68..91
// =========================================================================
function is_in_pit_x;
	input [2:0] sc;
	input [7:0] px;
	begin
		is_in_pit_x = 1'b0;
		case (sc)
			3'd2: if (px >= 8'd88 && px <= 8'd107) is_in_pit_x = 1'b1;
			3'd3: if (px >= 8'd20 && px <= 8'd39)  is_in_pit_x = 1'b1;
			3'd5: if (px >= 8'd68 && px <= 8'd91)  is_in_pit_x = 1'b1;
			default: is_in_pit_x = 1'b0;
		endcase
	end
endfunction

// Per-scene Goomba initial spawn X coordinate
function [7:0] get_goomba_spawn_vx;
	input [2:0] sc;
	begin
		case (sc)
			3'd0: get_goomba_spawn_vx = 8'd92;  // Scene 1: centered on top of the 5-block row (68..127)
			3'd1: get_goomba_spawn_vx = 8'd48;  // Scene 2: between 1st & 2nd warp pipes
			3'd2: get_goomba_spawn_vx = 8'd70;  // Scene 3: between tall pipe (61) and pit (88)
			3'd3: get_goomba_spawn_vx = 8'd96;  // Scene 4: right of pit (39) under high bricks
			3'd4: get_goomba_spawn_vx = 8'd80;  // Scene 5: center ground stretch
			3'd5: get_goomba_spawn_vx = 8'd144; // Scene 6: disabled (double-triangle stairs)
			3'd6: get_goomba_spawn_vx = 8'd76;  // Scene 7: center between the two pipes
			default: get_goomba_spawn_vx = 8'd60; // Scene 8: disabled (final flagpole scene)
		endcase
	end
endfunction

// Per-scene Goomba initial spawn Y coordinate (top of 12x12 sprite)
function [7:0] get_goomba_spawn_vy;
	input [2:0] sc;
	begin
		case (sc)
			3'd0: get_goomba_spawn_vy = 8'd56;    // Scene 1: flush on top of boxes (top=68 -> 68-12=56)
			default: get_goomba_spawn_vy = 8'd92; // Other scenes: flush on ground (104-12=92)
		endcase
	end
endfunction

// =========================================================================
// EXACT SOLID GEOMETRY MATCHING scenes.v PIXEL-FOR-PIXEL (160x120)
// =========================================================================
function is_solid;
	input [2:0] sc;
	input [7:0] px;
	input [7:0] py;
	begin
		is_solid = 1'b0;

		if (py >= GROUND_VY) begin
			// Ground is solid everywhere EXCEPT inside open pit gaps
			is_solid = !is_in_pit_x(sc, px);
		end else begin
			case (sc)
				// SCENE 1: Low "?" (36..47, 68..79), 5-block row (68..127, 68..79), High "?" (92..103, 34..45)
				3'd0: begin
					if (py >= 8'd68 && py <= 8'd79 && px >= 8'd36 && px <= 8'd47) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd79 && px >= 8'd68 && px <= 8'd127) is_solid = 1'b1;
					else if (py >= 8'd34 && py <= 8'd45 && px >= 8'd92 && px <= 8'd103) is_solid = 1'b1;
				end

				// SCENE 2: 3 warp pipes (lip + narrower shaft)
				3'd1: begin
					if ((py >= 8'd88 && py <= 8'd93 && px >= 8'd20 && px <= 8'd37) ||
					    (py >= 8'd94 && py <= 8'd103 && px >= 8'd22 && px <= 8'd35)) is_solid = 1'b1;
					else if ((py >= 8'd80 && py <= 8'd85 && px >= 8'd68 && px <= 8'd85) ||
					         (py >= 8'd86 && py <= 8'd103 && px >= 8'd70 && px <= 8'd83)) is_solid = 1'b1;
					else if ((py >= 8'd72 && py <= 8'd77 && px >= 8'd116 && px <= 8'd133) ||
					         (py >= 8'd78 && py <= 8'd103 && px >= 8'd118 && px <= 8'd131)) is_solid = 1'b1;
				end

				// SCENE 3: Tall pipe (44..61 lip / 46..59 shaft, 72..103) + 3-block bridge (84..119, 60..71)
				3'd2: begin
					if ((py >= 8'd72 && py <= 8'd77 && px >= 8'd44 && px <= 8'd61) ||
					    (py >= 8'd78 && py <= 8'd103 && px >= 8'd46 && px <= 8'd59)) is_solid = 1'b1;
					else if (py >= 8'd60 && py <= 8'd71 && px >= 8'd84 && px <= 8'd119) is_solid = 1'b1;
				end

				// SCENE 4: Low "?" (48..59, 68..79) + high 6-brick row (64..135, 34..45)
				3'd3: begin
					if (py >= 8'd68 && py <= 8'd79 && px >= 8'd48 && px <= 8'd59) is_solid = 1'b1;
					else if (py >= 8'd34 && py <= 8'd45 && px >= 8'd64 && px <= 8'd135) is_solid = 1'b1;
				end

				// SCENE 5: High 4-block tier (24..71, 34..45) + low "?" (60..71, 68..79) + right pair (96..119, 68..79)
				3'd4: begin
					if (py >= 8'd34 && py <= 8'd45 && px >= 8'd24 && px <= 8'd71) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd79 && px >= 8'd60 && px <= 8'd71) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd79 && px >= 8'd96 && px <= 8'd119) is_solid = 1'b1;
				end

				// SCENE 6: Twin 4-step brick pyramids (exact scenes.v bounds: 16..63 and 96..143)
				3'd5: begin
					if (py >= 8'd56 && py <= 8'd103 && px >= 8'd52 && px <= 8'd63) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd103 && px >= 8'd40 && px <= 8'd63) is_solid = 1'b1;
					else if (py >= 8'd80 && py <= 8'd103 && px >= 8'd28 && px <= 8'd63) is_solid = 1'b1;
					else if (py >= 8'd92 && py <= 8'd103 && px >= 8'd16 && px <= 8'd63) is_solid = 1'b1;
					else if (py >= 8'd56 && py <= 8'd103 && px >= 8'd96 && px <= 8'd107) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd103 && px >= 8'd96 && px <= 8'd119) is_solid = 1'b1;
					else if (py >= 8'd80 && py <= 8'd103 && px >= 8'd96 && px <= 8'd131) is_solid = 1'b1;
					else if (py >= 8'd92 && py <= 8'd103 && px >= 8'd96 && px <= 8'd143) is_solid = 1'b1;
				end

				// SCENE 7: 2 pipes (20..37, 122..139, top=86) + 4-block row (56..103, 68..79)
				3'd6: begin
					if ((py >= 8'd86 && py <= 8'd91 && px >= 8'd20 && px <= 8'd37) ||
					    (py >= 8'd92 && py <= 8'd103 && px >= 8'd22 && px <= 8'd35)) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd79 && px >= 8'd56 && px <= 8'd103) is_solid = 1'b1;
					else if ((py >= 8'd86 && py <= 8'd91 && px >= 8'd122 && px <= 8'd139) ||
					         (py >= 8'd92 && py <= 8'd103 && px >= 8'd124 && px <= 8'd137)) is_solid = 1'b1;
				end

				// SCENE 8: 4-step staircase (8..55, 56..103) + flagpole base block (74..85, 92..103)
				3'd7: begin
					if (py >= 8'd56 && py <= 8'd103 && px >= 8'd44 && px <= 8'd55) is_solid = 1'b1;
					else if (py >= 8'd68 && py <= 8'd103 && px >= 8'd32 && px <= 8'd55) is_solid = 1'b1;
					else if (py >= 8'd80 && py <= 8'd103 && px >= 8'd20 && px <= 8'd55) is_solid = 1'b1;
					else if (py >= 8'd92 && py <= 8'd103 && px >= 8'd8  && px <= 8'd55) is_solid = 1'b1;
					else if (py >= 8'd92 && py <= 8'd103 && px >= 8'd74 && px <= 8'd85) is_solid = 1'b1;
				end
			endcase
		end
	end
endfunction

// =========================================================================
// BI-DIRECTIONAL WALLS, UNDERSIDE HEAD-BONK, FLOOR HEIGHT & COLLISIONS
// =========================================================================
reg [8:0] prev_mario_x;
reg [7:0] prev_cur_vy;
reg [7:0] screen_vx;       // Mario X in virtual coordinates (0..159)
reg [2:0] scene_idx;
reg [2:0] win_state;       // WIN_NONE, WIN_CLIMB, WIN_SLIDE, WIN_DONE, DEAD_DONE
reg [6:0] win_vy;          // Override virtual Y during flagpole climb & slide
reg [7:0] win_frame_cnt;   // 60Hz frame counter for banner display

// Goomba physics & per-scene patrol state
reg       goomba_alive;    // 1 = active in current scene, 0 = stomped or disabled
reg [7:0] goomba_vx;       // Goomba X in virtual coordinates (0..148)
reg [7:0] goomba_vy;       // Goomba Y in virtual coordinates (56 on Scene 1 boxes, 92 on ground)
reg       goomba_dir;      // 1 = walking left, 0 = walking right
reg [3:0] goomba_anim_cnt; // Frame divider for smooth walking speed & foot flip

wire walk_flip = goomba_anim_cnt[3]; // Toggle foot mirror every 8 frames (~7.5 Hz)

wire signed [8:0] raw_dx  = $signed(mario_x - prev_mario_x);
wire signed [7:0] step_vx = (raw_dx > 9'sd0) ? 8'sd1 :
                            (raw_dx < 9'sd0) ? -8'sd1 : 8'sd0;

// Current virtual Y directly from movement_fsm's mario_y
wire [7:0] cur_vy  = (mario_y[7:1] >= 7'd8) ? ({1'b0, mario_y[7:1]} - 8'd8) : 8'd0;
wire [7:0] feet_vy = cur_vy + MARIO_H; // Bottom of Mario's feet (104 on ground)

// 1. HORIZONTAL WALL COLLISION (Symmetric BODY_L=3, BODY_R=12)
reg [7:0] cand_vx;
reg [7:0] next_vx;
reg [2:0] next_scene_idx;
reg       hit_wall;
reg       pole_touch;

always @(*) begin
	next_vx        = screen_vx;
	next_scene_idx = scene_idx;
	cand_vx        = screen_vx;
	hit_wall       = 1'b0;

	if (step_vx > 8'sd0) begin
		if (screen_vx >= 8'd159) begin
			next_vx        = 8'd0;
			next_scene_idx = scene_idx + 3'd1;
		end else begin
			cand_vx = screen_vx + 8'd1;
			hit_wall = is_solid(scene_idx, cand_vx + BODY_R, cur_vy + 8'd2)  ||
			           is_solid(scene_idx, cand_vx + BODY_R, cur_vy + 8'd6)  ||
			           is_solid(scene_idx, cand_vx + BODY_R, cur_vy + 8'd10) ||
			           is_solid(scene_idx, cand_vx + BODY_R, cur_vy + 8'd14);
			next_vx = hit_wall ? screen_vx : cand_vx;
		end
	end else if (step_vx < 8'sd0) begin
		if (screen_vx == 8'd0) begin
			next_vx = 8'd0;
		end else begin
			cand_vx = screen_vx - 8'd1;
			hit_wall = is_solid(scene_idx, cand_vx + BODY_L, cur_vy + 8'd2)  ||
			           is_solid(scene_idx, cand_vx + BODY_L, cur_vy + 8'd6)  ||
			           is_solid(scene_idx, cand_vx + BODY_L, cur_vy + 8'd10) ||
			           is_solid(scene_idx, cand_vx + BODY_L, cur_vy + 8'd14);
			next_vx = hit_wall ? screen_vx : cand_vx;
		end
	end

	// Flagpole shaft in Scene 8 is vx: 79..80, vy: 24..91 (strictly above base block 92..103)
	pole_touch = (next_scene_idx == 3'd7) &&
	             ((next_vx + BODY_R) >= 8'd79) &&
	             ((next_vx + BODY_L) <= 8'd80) &&
	             (feet_vy <= 8'd92) &&
	             (feet_vy >= 8'd24);
end

// Goomba pit, box-edge & wall lookahead so he never walks off platforms or into pits
wire goomba_on_s1_boxes = (scene_idx == 3'd0) && (goomba_vy == 8'd56);

wire goomba_over_pit = !goomba_on_s1_boxes &&
                       is_in_pit_x(scene_idx, goomba_vx + 8'd2) &&
                       is_in_pit_x(scene_idx, goomba_vx + 8'd9);

wire goomba_blocked_l = goomba_on_s1_boxes ? (goomba_vx <= 8'd68) :
                        ((goomba_vx <= 8'd2) ||
                         is_solid(scene_idx, goomba_vx - 8'd1, goomba_vy + 8'd8) ||
                         is_in_pit_x(scene_idx, goomba_vx - 8'd1));

wire goomba_blocked_r = goomba_on_s1_boxes ? (goomba_vx >= 8'd116) : // 116 + 12 = 128 (right edge of 68..127 boxes)
                        ((goomba_vx >= 8'd146) ||
                         is_solid(scene_idx, goomba_vx + 8'd12, goomba_vy + 8'd8) ||
                         is_in_pit_x(scene_idx, goomba_vx + 8'd12));

// Goomba AABB overlap with Mario's body (disabled in Scene 6 / 3'd5 and final Scene 8 / 3'd7)
wire goomba_active = goomba_alive && (scene_idx != 3'd5) && (scene_idx != 3'd7);
wire goomba_x_hit  = ((next_vx + BODY_R) >= (goomba_vx + 8'd1)) &&
                     ((next_vx + BODY_L) <= (goomba_vx + 8'd10));
wire goomba_y_hit  = (feet_vy >= (goomba_vy + 8'd2)) &&
                     (cur_vy  <= (goomba_vy + 8'd11));

// Stomp if Mario is falling downward onto the upper half of the Goomba
wire mario_falling = (cur_vy > prev_cur_vy);
wire goomba_stomp  = goomba_active && goomba_x_hit && goomba_y_hit &&
                     mario_falling && (feet_vy <= (goomba_vy + 8'd6));
wire goomba_kill   = goomba_active && goomba_x_hit && goomba_y_hit &&
                     !goomba_stomp;

// Pit fall death: Mario falls below the bottom of the screen (vy = 120)
wire pit_fall = (feet_vy >= 8'd120);

// 2. UNDERSIDE HEAD-BONK DETECTION (Prevents jumping through bottom of boxes)
wire [7:0] hx1 = next_vx + BODY_L;
wire [7:0] hx2 = next_vx + BODY_R;

always @(*) begin
	head_bonk = 1'b0;
	if (cur_vy >= 8'd3) begin
		head_bonk = is_solid(next_scene_idx, hx1, cur_vy - 8'd1) ||
		            is_solid(next_scene_idx, hx2, cur_vy - 8'd1) ||
		            is_solid(next_scene_idx, hx1, cur_vy - 8'd2) ||
		            is_solid(next_scene_idx, hx2, cur_vy - 8'd2);
	end
end

// 3. TOP-SURFACE FLOOR LOOKUP (Exact same BODY_L..BODY_R span as wall checks)
wire [7:0] fx1 = next_vx + BODY_L;
wire [7:0] fx2 = next_vx + BODY_R;

// Both left and right edges of Mario's feet must be inside the pit gap before he drops
wire over_open_pit = is_in_pit_x(next_scene_idx, fx1) && is_in_pit_x(next_scene_idx, fx2);

reg [7:0] found_surface_vy;
reg [7:0] mario_top_vy;

always @(*) begin
	// If Mario is over an open pit, drop floor below the bottom of the screen (128)
	// Otherwise default to main ground level (104)
	found_surface_vy = over_open_pit ? 8'd128 : GROUND_VY;

	case (next_scene_idx)
		// SCENE 1: High "?" (top=34, 92..103), Low "?" (36..47) & 5-block row (68..127, top=68)
		3'd0: begin
			if ((feet_vy <= 8'd34) && (fx2 >= 8'd92 && fx1 <= 8'd103))
				found_surface_vy = 8'd34;
			else if ((feet_vy <= 8'd68) && (
				(fx2 >= 8'd36 && fx1 <= 8'd47) ||
				(fx2 >= 8'd68 && fx1 <= 8'd127)))
				found_surface_vy = 8'd68;
		end

		// SCENE 2: 3 warp pipes (tops at 88, 80, 72; x: 20..37, 68..85, 116..133)
		3'd1: begin
			if ((feet_vy <= 8'd88) && (fx2 >= 8'd20 && fx1 <= 8'd37))
				found_surface_vy = 8'd88;
			else if ((feet_vy <= 8'd80) && (fx2 >= 8'd68 && fx1 <= 8'd85))
				found_surface_vy = 8'd80;
			else if ((feet_vy <= 8'd72) && (fx2 >= 8'd116 && fx1 <= 8'd133))
				found_surface_vy = 8'd72;
		end

		// SCENE 3: Floating bridge (top=60, 84..119), Tall pipe (top=72, 44..61)
		3'd2: begin
			if ((feet_vy <= 8'd60) && (fx2 >= 8'd84 && fx1 <= 8'd119))
				found_surface_vy = 8'd60;
			else if ((feet_vy <= 8'd72) && (fx2 >= 8'd44 && fx1 <= 8'd61))
				found_surface_vy = 8'd72;
		end

		// SCENE 4: High 6-brick row (top=34, 64..135), Low "?" (top=68, 48..59)
		3'd3: begin
			if ((feet_vy <= 8'd34) && (fx2 >= 8'd64 && fx1 <= 8'd135))
				found_surface_vy = 8'd34;
			else if ((feet_vy <= 8'd68) && (fx2 >= 8'd48 && fx1 <= 8'd59))
				found_surface_vy = 8'd68;
		end

		// SCENE 5: High 4-block tier (top=34, 24..71), Low "?" (60..71) & right pair (96..119, top=68)
		3'd4: begin
			if ((feet_vy <= 8'd34) && (fx2 >= 8'd24 && fx1 <= 8'd71))
				found_surface_vy = 8'd34;
			else if ((feet_vy <= 8'd68) && (
				(fx2 >= 8'd60 && fx1 <= 8'd71) ||
				(fx2 >= 8'd96 && fx1 <= 8'd119)))
				found_surface_vy = 8'd68;
		end

		// SCENE 6: Twin 4-step pyramids (16..63 and 96..143; tops at 56, 68, 80, 92)
		3'd5: begin
			if ((feet_vy <= 8'd56) && ((fx2 >= 8'd52 && fx1 <= 8'd63) || (fx2 >= 8'd96 && fx1 <= 8'd107)))
				found_surface_vy = 8'd56;
			else if ((feet_vy <= 8'd68) && ((fx2 >= 8'd40 && fx1 <= 8'd63) || (fx2 >= 8'd96 && fx1 <= 8'd119)))
				found_surface_vy = 8'd68;
			else if ((feet_vy <= 8'd80) && ((fx2 >= 8'd28 && fx1 <= 8'd63) || (fx2 >= 8'd96 && fx1 <= 8'd131)))
				found_surface_vy = 8'd80;
			else if ((feet_vy <= 8'd92) && ((fx2 >= 8'd16 && fx1 <= 8'd63) || (fx2 >= 8'd96 && fx1 <= 8'd143)))
				found_surface_vy = 8'd92;
		end

		// SCENE 7: 4-block row (top=68, 56..103), 2 pipes (top=86, 20..37 and 122..139)
		3'd6: begin
			if ((feet_vy <= 8'd68) && (fx2 >= 8'd56 && fx1 <= 8'd103))
				found_surface_vy = 8'd68;
			else if ((feet_vy <= 8'd86) && (
				(fx2 >= 8'd20  && fx1 <= 8'd37) ||
				(fx2 >= 8'd122 && fx1 <= 8'd139)))
				found_surface_vy = 8'd86;
		end

		// SCENE 8: 4-step staircase (8..55; tops 56, 68, 80, 92) + flagpole base (74..85, top=92)
		3'd7: begin
			if ((feet_vy <= 8'd56) && (fx2 >= 8'd44 && fx1 <= 8'd55))
				found_surface_vy = 8'd56;
			else if ((feet_vy <= 8'd68) && (fx2 >= 8'd32 && fx1 <= 8'd55))
				found_surface_vy = 8'd68;
			else if ((feet_vy <= 8'd80) && (fx2 >= 8'd20 && fx1 <= 8'd55))
				found_surface_vy = 8'd80;
			else if ((feet_vy <= 8'd92) && (
				(fx2 >= 8'd8  && fx1 <= 8'd55) ||
				(fx2 >= 8'd74 && fx1 <= 8'd85)))
				found_surface_vy = 8'd92;
		end
	endcase

	mario_top_vy  = (found_surface_vy >= MARIO_H) ? (found_surface_vy - MARIO_H) : 8'd0;
	dynamic_floor = (mario_top_vy + 8'd8) << 1; // 88 -> 192 on ground, 112 -> 240 in pit
end

// =========================================================================
// SCENE PROGRESSION, GOOMBA PATROL/PITS, DEATH, FLAGPOLE WIN & RESET
// =========================================================================
always @(posedge clk or negedge rst) begin
	if (!rst) begin
		prev_mario_x    <= 9'd60;
		prev_cur_vy     <= 8'd88;
		screen_vx       <= 8'd8;
		scene_idx       <= 3'd0;
		win_state       <= WIN_NONE;
		win_vy          <= 7'd88;
		win_frame_cnt   <= 8'd0;
		win_reset_pulse <= 1'b0;
		goomba_alive    <= 1'b1;
		goomba_vx       <= get_goomba_spawn_vx(3'd0);
		goomba_vy       <= get_goomba_spawn_vy(3'd0);
		goomba_dir      <= 1'b1;
		goomba_anim_cnt <= 4'd0;
	end else begin
		win_reset_pulse <= 1'b0;

		if (frame_tick) begin
			prev_mario_x <= mario_x;
			prev_cur_vy  <= cur_vy;

			case (win_state)
				WIN_NONE: begin
					screen_vx     <= next_vx;
					scene_idx     <= next_scene_idx;
					win_frame_cnt <= 8'd0;

					// Spawn Goomba when entering a new scene (disabled in Scene 6 / 3'd5 & Scene 8 / 3'd7)
					if (next_scene_idx != scene_idx) begin
						goomba_alive    <= (next_scene_idx != 3'd5) && (next_scene_idx != 3'd7);
						goomba_vx       <= get_goomba_spawn_vx(next_scene_idx);
						goomba_vy       <= get_goomba_spawn_vy(next_scene_idx);
						goomba_dir      <= 1'b1;
						goomba_anim_cnt <= 4'd0;
					end else if (goomba_stomp) begin
						goomba_alive <= 1'b0;
					end else if (goomba_active) begin
						goomba_anim_cnt <= goomba_anim_cnt + 4'd1;

						// If Goomba is over a pit, he falls down instead of floating across
						if (goomba_over_pit || (!goomba_on_s1_boxes && (goomba_vy > 8'd92))) begin
							if (goomba_vy < 8'd120)
								goomba_vy <= goomba_vy + 8'd2;
							else
								goomba_alive <= 1'b0;
						end else if (goomba_anim_cnt[1:0] == 2'b00) begin
							// Walk 1px every 4 frames (15 px/sec) and turn around at box edges, pits, or walls
							if (goomba_dir) begin
								if (goomba_blocked_l)
									goomba_dir <= 1'b0;
								else
									goomba_vx <= goomba_vx - 8'd1;
							end else begin
								if (goomba_blocked_r)
									goomba_dir <= 1'b1;
								else
									goomba_vx <= goomba_vx + 8'd1;
							end
						end
					end

					if (goomba_kill || pit_fall) begin
						win_state     <= DEAD_DONE;
						win_vy        <= pit_fall ? 7'd120 : cur_vy[6:0];
						win_frame_cnt <= 8'd0;
					end else if (pole_touch) begin
						win_state <= WIN_CLIMB;
						screen_vx <= 8'd72;       // Center Mario on flagpole shaft (vx: 79..80)
						win_vy    <= cur_vy[6:0]; // Start climb from current height
					end
				end

				WIN_CLIMB: begin
					screen_vx <= 8'd72;
					if (win_vy > 7'd24) begin
						win_vy <= win_vy - 7'd1;  // Rise smoothly to top finial (vy = 24)
					end else begin
						win_vy    <= 7'd24;
						win_state <= WIN_SLIDE;
					end
				end

				WIN_SLIDE: begin
					screen_vx <= 8'd72;
					if (win_vy < 7'd76) begin
						win_vy <= win_vy + 7'd1;  // Slide down onto flagpole base block (feet at 92)
					end else begin
						win_vy        <= 7'd76;
						win_frame_cnt <= 8'd0;
						win_state     <= WIN_DONE;
					end
				end

				WIN_DONE: begin
					screen_vx <= 8'd72;
					win_vy    <= 7'd76;
					// Display "YOU WIN!" banner for 180 frames (~3 seconds @ 60Hz), then reset to Scene 1
					if (win_frame_cnt < 8'd180) begin
						win_frame_cnt <= win_frame_cnt + 8'd1;
					end else begin
						win_reset_pulse <= 1'b1;
						prev_mario_x    <= 9'd60;
						prev_cur_vy     <= 8'd88;
						screen_vx       <= 8'd8;
						scene_idx       <= 3'd0;
						win_vy          <= 7'd88;
						win_frame_cnt   <= 8'd0;
						goomba_alive    <= 1'b1;
						goomba_vx       <= get_goomba_spawn_vx(3'd0);
						goomba_vy       <= get_goomba_spawn_vy(3'd0);
						goomba_dir      <= 1'b1;
						win_state       <= WIN_NONE;
					end
				end

				DEAD_DONE: begin
					// Display "GAME OVER" banner for 120 frames (~2 seconds @ 60Hz), then reset to Scene 1
					if (win_frame_cnt < 8'd120) begin
						win_frame_cnt <= win_frame_cnt + 8'd1;
					end else begin
						win_reset_pulse <= 1'b1;
						prev_mario_x    <= 9'd60;
						prev_cur_vy     <= 8'd88;
						screen_vx       <= 8'd8;
						scene_idx       <= 3'd0;
						win_vy          <= 7'd88;
						win_frame_cnt   <= 8'd0;
						goomba_alive    <= 1'b1;
						goomba_vx       <= get_goomba_spawn_vx(3'd0);
						goomba_vy       <= get_goomba_spawn_vy(3'd0);
						goomba_dir      <= 1'b1;
						win_state       <= WIN_NONE;
					end
				end

				default: win_state <= WIN_NONE;
			endcase
		end
	end
end

// =========================================================================
// VIRTUAL COORDINATES (160x120) & SCENES 1..8
// =========================================================================
reg [7:0] vx;
reg [6:0] vy;

wire [23:0] scene1_color, scene2_color, scene3_color, scene4_color;
wire [23:0] scene5_color, scene6_color, scene7_color, scene8_color;

scene1 u_scene1 (.vx(vx), .vy(vy), .color(scene1_color));
scene2_v2 u_scene2 (.vx(vx), .vy(vy), .color(scene2_color));
scene3 u_scene3 (.vx(vx), .vy(vy), .color(scene3_color));
scene4 u_scene4 (.vx(vx), .vy(vy), .color(scene4_color));
scene5 u_scene5 (.vx(vx), .vy(vy), .color(scene5_color));
scene6 u_scene6 (.vx(vx), .vy(vy), .color(scene6_color));
scene7 u_scene7 (.vx(vx), .vy(vy), .color(scene7_color));
scene8 u_scene8 (.vx(vx), .vy(vy), .color(scene8_color));

reg [23:0] scene_rgb;
always @(*) begin
	case (scene_idx)
		3'd0: scene_rgb = scene1_color;
		3'd1: scene_rgb = scene2_color;
		3'd2: scene_rgb = scene3_color;
		3'd3: scene_rgb = scene4_color;
		3'd4: scene_rgb = scene5_color;
		3'd5: scene_rgb = scene6_color;
		3'd6: scene_rgb = scene7_color;
		3'd7: scene_rgb = scene8_color;
	endcase
end

// =========================================================================
// MARIO & NATIVE 12x12 GOOMBA SPRITE ROM LOOKUPS
// =========================================================================
wire [7:0] mario_vx = screen_vx;
wire [6:0] mario_vy = (win_state != WIN_NONE) ? win_vy : cur_vy[6:0];
wire       mario_dir = (win_state != WIN_NONE) ? 1'b0 : left;

wire in_box = (vx >= mario_vx) &&
              (vx <  mario_vx + 8'd16) &&
              (vy >= mario_vy) &&
              (vy <  mario_vy + 7'd16);

wire [7:0] diff_x = vx - mario_vx;
wire [6:0] diff_y = vy - mario_vy;

wire [3:0] rel_x = diff_x[3:0];
wire [3:0] rel_y = diff_y[3:0];
wire [3:0] rom_x = mario_dir ? ~rel_x : rel_x;

wire [3:0] mario_color;
mario_sprite_rom u_mario_rom (
	.frame_id ({2'b00, mario_dir}),
	.row (rel_y),
	.col (rom_x),
	.color_idx (mario_color)
);

// Goomba native 12x12 virtual bounding box
wire in_goomba_box = goomba_active &&
                     (vx >= goomba_vx) &&
                     (vx <  goomba_vx + GOOMBA_SZ) &&
                     (vy >= goomba_vy[6:0]) &&
                     (vy <  goomba_vy[6:0] + GOOMBA_SZ[6:0]);

wire [7:0] g_diff_x = vx - goomba_vx;
wire [6:0] g_diff_y = vy - goomba_vy[6:0];

wire [3:0] g_rel_x = g_diff_x[3:0];
wire [3:0] g_rel_y = g_diff_y[3:0];
wire [3:0] g_rom_x = walk_flip ? (4'd11 - g_rel_x) : g_rel_x;

wire [3:0] goomba_color;
goomba_sprite_rom u_goomba_rom (
	.row      (g_rel_y),
	.col      (g_rom_x),
	.color_id (goomba_color)
);

// =========================================================================
// "YOU WIN!" / "GAME OVER" PIXEL BANNER OVERLAY
// =========================================================================
wire       banner_on     = (win_state == WIN_DONE) || (win_state == DEAD_DONE);
wire       in_win_banner = banner_on &&
                           (vx >= 8'd38) && (vx < 8'd122) &&
                           (vy >= 7'd34) && (vy < 7'd50);

wire       win_border    = (vx == 8'd38) || (vx == 8'd121) ||
                           (vy == 7'd34) || (vy == 7'd49);

wire [6:0] win_tx_x      = vx - 8'd44;
wire [3:0] win_tx_y      = vy - 7'd38;
wire [3:0] win_char_idx  = win_tx_x[6:3]; // Up to 9 characters ("YOU WIN!" / "GAME OVER")
wire [2:0] win_cx        = win_tx_x[2:0];
wire [2:0] win_cy        = win_tx_y[2:0];

reg win_text_on;
always @(*) begin
	win_text_on = 1'b0;
	if (banner_on &&
	    (vx >= 8'd44) && (vx < 8'd116) &&
	    (vy >= 7'd38) && (vy < 7'd46)) begin
		if (win_state == WIN_DONE) begin
			// "YOU WIN!" (chars 0..7)
			case (win_char_idx)
				4'd0: // 'Y'
					win_text_on = ((win_cy < 3'd4) && (win_cx == win_cy || win_cx == (3'd6 - win_cy))) ||
					              ((win_cy >= 3'd4) && (win_cx == 3'd3));
				4'd1: // 'O'
					win_text_on = ((win_cy == 3'd0 || win_cy == 3'd7) && win_cx >= 3'd1 && win_cx <= 3'd5) ||
					              ((win_cx == 3'd1 || win_cx == 3'd5) && win_cy >= 3'd1 && win_cy <= 3'd6);
				4'd2: // 'U'
					win_text_on = ((win_cx == 3'd1 || win_cx == 3'd5) && win_cy <= 3'd6) ||
					              (win_cy == 3'd7 && win_cx >= 3'd2 && win_cx <= 3'd4);
				4'd3: // ' '
					win_text_on = 1'b0;
				4'd4: // 'W'
					win_text_on = (win_cx == 3'd0 || win_cx == 3'd6) ||
					              (win_cx == 3'd3 && win_cy >= 3'd3) ||
					              (win_cy == 3'd7 && (win_cx == 3'd1 || win_cx == 3'd2 || win_cx == 3'd4 || win_cx == 3'd5));
				4'd5: // 'I'
					win_text_on = ((win_cy == 3'd0 || win_cy == 3'd7) && (win_cx >= 3'd1 && win_cx <= 3'd5)) ||
					              (win_cx == 3'd3);
				4'd6: // 'N'
					win_text_on = (win_cx == 3'd1 || win_cx == 3'd5) ||
					              (win_cx == win_cy && win_cx >= 3'd1 && win_cx <= 3'd5);
				4'd7: // '!'
					win_text_on = (win_cx == 3'd3 && (win_cy <= 3'd4 || win_cy == 3'd6 || win_cy == 3'd7));
				default: win_text_on = 1'b0;
			endcase
		end else begin
			// "GAME OVER" (chars 0..8)
			case (win_char_idx)
				4'd0: // 'G'
					win_text_on = ((win_cy == 3'd0 || win_cy == 3'd7) && win_cx >= 3'd1 && win_cx <= 3'd5) ||
					              (win_cx == 3'd1 && win_cy >= 3'd1 && win_cy <= 3'd6) ||
					              (win_cx == 3'd5 && win_cy >= 3'd4 && win_cy <= 3'd6) ||
					              (win_cy == 3'd4 && win_cx >= 3'd3 && win_cx <= 3'd5);
				4'd1: // 'A'
					win_text_on = (win_cy == 3'd0 && win_cx >= 3'd2 && win_cx <= 3'd4) ||
					              ((win_cx == 3'd1 || win_cx == 3'd5) && win_cy >= 3'd1) ||
					              (win_cy == 3'd4 && win_cx >= 3'd1 && win_cx <= 3'd5);
				4'd2: // 'M'
					win_text_on = (win_cx == 3'd0 || win_cx == 3'd6) ||
					              (win_cy == 3'd1 && (win_cx == 3'd1 || win_cx == 3'd5)) ||
					              (win_cy == 3'd2 && (win_cx == 3'd2 || win_cx == 3'd4)) ||
					              (win_cy == 3'd3 && win_cx == 3'd3);
				4'd3: // 'E'
					win_text_on = (win_cx == 3'd1) ||
					              ((win_cy == 3'd0 || win_cy == 3'd7) && win_cx >= 3'd1 && win_cx <= 3'd5) ||
					              (win_cy == 3'd3 && win_cx >= 3'd1 && win_cx <= 3'd4);
				4'd4: // ' '
					win_text_on = 1'b0;
				4'd5: // 'O'
					win_text_on = ((win_cy == 3'd0 || win_cy == 3'd7) && win_cx >= 3'd1 && win_cx <= 3'd5) ||
					              ((win_cx == 3'd1 || win_cx == 3'd5) && win_cy >= 3'd1 && win_cy <= 3'd6);
				4'd6: // 'V'
					win_text_on = ((win_cx == 3'd1 || win_cx == 3'd5) && win_cy <= 3'd4) ||
					              ((win_cx == 3'd2 || win_cx == 3'd4) && (win_cy == 3'd5 || win_cy == 3'd6)) ||
					              (win_cx == 3'd3 && win_cy == 3'd7);
				4'd7: // 'E'
					win_text_on = (win_cx == 3'd1) ||
					              ((win_cy == 3'd0 || win_cy == 3'd7) && win_cx >= 3'd1 && win_cx <= 3'd5) ||
					              (win_cy == 3'd3 && win_cx >= 3'd1 && win_cx <= 3'd4);
				4'd8: // 'R'
					win_text_on = (win_cx == 3'd1) ||
					              ((win_cy == 3'd0 || win_cy == 3'd3) && win_cx >= 3'd1 && win_cx <= 3'd4) ||
					              (win_cx == 3'd5 && (win_cy == 3'd1 || win_cy == 3'd2)) ||
					              (win_cx == win_cy && win_cy >= 3'd4);
				default: win_text_on = 1'b0;
			endcase
		end
	end
end

wire [23:0] banner_text_color = (win_state == WIN_DONE) ? 24'hFC9838 : 24'hD82800; // Gold vs Red
wire [23:0] win_banner_rgb    = win_border  ? 24'hFCFCFC :
                                win_text_on ? banner_text_color :
                                              24'h000000;

// =========================================================================
// LAYER COMPOSITOR & RGB PALETTE (Banner -> Mario -> Goomba -> Scene)
// =========================================================================
wire draw_mario  = in_box && (mario_color != 4'h0);
wire draw_goomba = in_goomba_box && (goomba_color != 4'h0);

wire [3:0] active_sprite_color = draw_mario ? mario_color : goomba_color;

reg [23:0] sprite_rgb;
always @(*) begin
	case (active_sprite_color)
		4'h1: sprite_rgb = 24'hD82800; // Mario Red / Goomba Cap
		4'h2: sprite_rgb = 24'hFC9838; // Skin / Peach
		4'h3: sprite_rgb = 24'h887000; // Hair / Boots / Goomba Feet Brown
		4'h4: sprite_rgb = 24'hFCFCFC; // White eye sclera
		default: sprite_rgb = 24'h5C94FC;
	endcase
end

wire [23:0] final_rgb = in_win_banner               ? win_banner_rgb :
                        (draw_mario || draw_goomba) ? sprite_rgb     :
                                                      scene_rgb;

// =========================================================================
// WRITE TO FRAME BUFFER (Only during !active_pixels to prevent scanline lines)
// =========================================================================
wire [14:0] calc_addr = ({7'd0, vx} * 15'd120) + {8'd0, vy};

reg [1:0] wr_state;
localparam WR_SETUP = 2'd0,
           WR_PULSE = 2'd1,
           WR_HOLD  = 2'd2;

always @(posedge clk or negedge rst) begin
	if (!rst) begin
		wr_state                             <= WR_SETUP;
		idx_location                         <= 15'd0;
		vx                                   <= 8'd0;
		vy                                   <= 7'd0;
		the_vga_draw_frame_write_mem_address <= 15'd0;
		the_vga_draw_frame_write_mem_data    <= 24'd0;
		the_vga_draw_frame_write_a_pixel     <= 1'b0;
	end else if (!active_pixels) begin
		case (wr_state)
			WR_SETUP: begin
				the_vga_draw_frame_write_a_pixel     <= 1'b0;
				idx_location                         <= calc_addr;
				the_vga_draw_frame_write_mem_address <= calc_addr;
				the_vga_draw_frame_write_mem_data    <= final_rgb;
				wr_state                             <= WR_PULSE;
			end

			WR_PULSE: begin
				the_vga_draw_frame_write_a_pixel <= 1'b1;
				wr_state                         <= WR_HOLD;
			end

			WR_HOLD: begin
				the_vga_draw_frame_write_a_pixel <= 1'b0;
				if (vx == VIRTUAL_PIXEL_WIDTH - 1) begin
					vx <= 8'd0;
					if (vy == VIRTUAL_PIXEL_HEIGHT - 1)
						vy <= 7'd0;
					else
						vy <= vy + 7'd1;
				end else begin
					vx <= vx + 8'd1;
				end
				wr_state <= WR_SETUP;
			end

			default: wr_state <= WR_SETUP;
		endcase
	end else begin
		the_vga_draw_frame_write_a_pixel <= 1'b0;
		wr_state                         <= WR_SETUP;
	end
end

// LEDR[9:7] shows current scene (0..7), LEDR[6] shows flagpole win/death, LEDR[5:0] shows write address
assign LEDR = {scene_idx, (win_state != WIN_NONE), the_vga_draw_frame_write_mem_address[5:0]};

endmodule