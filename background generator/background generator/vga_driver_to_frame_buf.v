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

// Original 16x16 virtual pixel Mario size
localparam [7:0] MARIO_H = 8'd16;

/* idx_location stores all the locations in the */
reg [14:0] idx_location;
/* !!!!!!!!!NOTE!!!!!!!
 - FLAG logic is a bad way to approach this, but I was lazy - I should implement this as an FSM for the button grabs.  */
reg flag1;
reg flag2;

// =========================================================================
// 60Hz FRAME TICK & MARIO MOVEMENT FSM (Unchanged movement_fsm)
// =========================================================================
reg frame_done_check;
always @(posedge clk or negedge rst) begin
	if (!rst)
		frame_done_check <= 1'b0;
	else
		frame_done_check <= frame_done;
end
wire frame_tick = frame_done && !frame_done_check;

wire [8:0] mario_x;
wire [7:0] mario_y;
wire left;
wire [2:0] frame;

movement_fsm movement(
	.clk(clk),
	.rst(rst),
	.frame_tick(frame_tick),
	.KEY(KEY[2:0]),
	.mario_x(mario_x),
	.mario_y(mario_y),
	.left(left),
	.frame(frame)
);

// =========================================================================
// SOLID COLLISION MAP FOR ALL 8 SCENES (160x120 Virtual Space)
// =========================================================================
function is_solid;
	input [2:0] sc;
	input [7:0] px;
	input [7:0] py;
	begin
		is_solid = 1'b0;

		if (py < 8'd120) begin
			case (sc)
				// SCENE 1: Solid ground + low "?" block + 5-block cluster + high "?" block
				3'd0: begin
					if (py >= 8'd104) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd36 && px < 8'd48) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd68 && px < 8'd128) is_solid = 1'b1;
					else if (py >= 8'd34 && py < 8'd46 && px >= 8'd92 && px < 8'd104) is_solid = 1'b1;
				end

				// SCENE 2: Solid ground + 3 warp pipes
				3'd1: begin
					if (py >= 8'd104) is_solid = 1'b1;
					else if (py >= 8'd88 && px >= 8'd20 && px <= 8'd37) is_solid = 1'b1;
					else if (py >= 8'd80 && px >= 8'd68 && px <= 8'd85) is_solid = 1'b1;
					else if (py >= 8'd72 && px >= 8'd116 && px <= 8'd133) is_solid = 1'b1;
				end

				// SCENE 3: Ground with pit (88..107) + tall pipe + 3-block floating bridge
				3'd2: begin
					if (py >= 8'd104 && (px < 8'd88 || px >= 8'd108)) is_solid = 1'b1;
					else if (py >= 8'd72 && px >= 8'd44 && px <= 8'd61) is_solid = 1'b1;
					else if (py >= 8'd60 && py < 8'd72 && px >= 8'd84 && px < 8'd120) is_solid = 1'b1;
				end

				// SCENE 4: Ground with pit (20..39) + low "?" block + high 6-brick row
				3'd3: begin
					if (py >= 8'd104 && (px < 8'd20 || px >= 8'd40)) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd48 && px < 8'd60) is_solid = 1'b1;
					else if (py >= 8'd34 && py < 8'd46 && px >= 8'd64 && px < 8'd136) is_solid = 1'b1;
				end

				// SCENE 5: Solid ground + high 4-block tier + low "?" + right brick pair
				3'd4: begin
					if (py >= 8'd104) is_solid = 1'b1;
					else if (py >= 8'd34 && py < 8'd46 && px >= 8'd24 && px < 8'd72) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd60 && px < 8'd72) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd96 && px < 8'd120) is_solid = 1'b1;
				end

				// SCENE 6: Ground with center pit (68..91) + twin 4-step brick pyramids
				3'd5: begin
					if (py >= 8'd104 && (px < 8'd68 || px >= 8'd92)) is_solid = 1'b1;
					// Left ascending pyramid (vx: 16..63)
					else if (py >= 8'd56 && px >= 8'd52 && px < 8'd64) is_solid = 1'b1;
					else if (py >= 8'd68 && px >= 8'd40 && px < 8'd64) is_solid = 1'b1;
					else if (py >= 8'd80 && px >= 8'd28 && px < 8'd64) is_solid = 1'b1;
					else if (py >= 8'd92 && px >= 8'd16 && px < 8'd64) is_solid = 1'b1;
					// Right descending pyramid (vx: 96..143)
					else if (py >= 8'd56 && px >= 8'd96 && px < 8'd108) is_solid = 1'b1;
					else if (py >= 8'd68 && px >= 8'd96 && px < 8'd120) is_solid = 1'b1;
					else if (py >= 8'd80 && px >= 8'd96 && px < 8'd132) is_solid = 1'b1;
					else if (py >= 8'd92 && px >= 8'd96 && px < 8'd144) is_solid = 1'b1;
				end

				// SCENE 7: Solid ground + 2 pipes + 4-block row
				3'd6: begin
					if (py >= 8'd104) is_solid = 1'b1;
					else if (py >= 8'd86 && px >= 8'd20 && px <= 8'd37) is_solid = 1'b1;
					else if (py >= 8'd68 && py < 8'd80 && px >= 8'd56 && px < 8'd104) is_solid = 1'b1;
					else if (py >= 8'd86 && px >= 8'd122 && px <= 8'd139) is_solid = 1'b1;
				end

				// SCENE 8: Solid ground + 4-step staircase + flagpole base block
				3'd7: begin
					if (py >= 8'd104) is_solid = 1'b1;
					else if (py >= 8'd56 && px >= 8'd44 && px < 8'd56) is_solid = 1'b1;
					else if (py >= 8'd68 && px >= 8'd32 && px < 8'd56) is_solid = 1'b1;
					else if (py >= 8'd80 && px >= 8'd20 && px < 8'd56) is_solid = 1'b1;
					else if (py >= 8'd92 && px >= 8'd8  && px < 8'd56) is_solid = 1'b1;
					else if (py >= 8'd92 && px >= 8'd74 && px < 8'd86) is_solid = 1'b1;
				end
			endcase
		end
	end
endfunction

// =========================================================================
// PHYSICS ENGINE: WALL COLLISION, FLOOR CLAMPING, GRAVITY & PIT FALLS
// =========================================================================
reg [8:0] prev_mario_x;
reg [7:0] screen_vx;       // Mario X in virtual coordinates (0..159)
reg [7:0] screen_vy;       // Mario Y in virtual coordinates (0..119)
reg signed [4:0] vel_y;    // Vertical velocity in virtual pixels/frame
reg       grav_div;        // Gravity divider for smooth jump arcs
reg       on_ground;       // 1 when standing on floor/pipe/block
reg [2:0] scene_idx;

wire signed [8:0] raw_dx = $signed(mario_x - prev_mario_x);
wire signed [7:0] step_vx = (raw_dx > 9'sd0) ? 8'sd1 :
                            (raw_dx < 9'sd0) ? -8'sd1 : 8'sd0;
wire jump_pressed = (KEY[1] == 1'b0);

// Combinational next-state physics calculations
reg [7:0] cand_vx;
reg [7:0] next_vx;
reg signed [8:0] cand_vy_s;
reg [7:0] cand_vy;
reg [7:0] next_vy;
reg signed [4:0] next_vel_y;
reg signed [4:0] final_vel_y;
reg       next_grav_div;
reg       next_on_ground;
reg [2:0] next_scene_idx;
reg       hit_wall;
reg       landed;
reg       hit_head;

always @(*) begin
	next_vx        = screen_vx;
	next_vy        = screen_vy;
	next_vel_y     = vel_y;
	final_vel_y    = vel_y;
	next_grav_div  = grav_div;
	next_on_ground = on_ground;
	next_scene_idx = scene_idx;
	cand_vx        = screen_vx;
	cand_vy_s      = 9'sd0;
	cand_vy        = screen_vy;
	hit_wall       = 1'b0;
	landed         = 1'b0;
	hit_head       = 1'b0;

	// -----------------------------------------------------------------
	// 1. HORIZONTAL MOVEMENT & WALL COLLISION (3-point edge hitbox)
	// -----------------------------------------------------------------
	if (step_vx > 8'sd0) begin
		if (screen_vx >= 8'd159) begin
			next_vx        = 8'd0;
			next_scene_idx = scene_idx + 3'd1;
		end else begin
			cand_vx = screen_vx + 8'd1;
			hit_wall = is_solid(scene_idx, cand_vx + 8'd12, screen_vy + 8'd2)  ||
			           is_solid(scene_idx, cand_vx + 8'd12, screen_vy + 8'd8)  ||
			           is_solid(scene_idx, cand_vx + 8'd12, screen_vy + MARIO_H - 8'd2);
			next_vx = hit_wall ? screen_vx : cand_vx;
		end
	end else if (step_vx < 8'sd0) begin
		if (screen_vx == 8'd0) begin
			next_vx = 8'd0;
		end else begin
			cand_vx = screen_vx - 8'd1;
			hit_wall = is_solid(scene_idx, cand_vx + 8'd3, screen_vy + 8'd2)  ||
			           is_solid(scene_idx, cand_vx + 8'd3, screen_vy + 8'd8)  ||
			           is_solid(scene_idx, cand_vx + 8'd3, screen_vy + MARIO_H - 8'd2);
			next_vx = hit_wall ? screen_vx : cand_vx;
		end
	end

	// -----------------------------------------------------------------
	// 2. JUMP INITIATION & GRAVITY ACCELERATION (High jump: -7)
	// -----------------------------------------------------------------
	if (jump_pressed && on_ground) begin
		next_vel_y    = -5'sd7; // Clears tall pipes (vy = 72) and reaches all pits
		next_grav_div = 1'b0;
	end else begin
		next_grav_div = ~grav_div;
		if (grav_div && vel_y < 5'sd4)
			next_vel_y = vel_y + 5'sd1;
		else
			next_vel_y = vel_y;
	end

	// -----------------------------------------------------------------
	// 3. VERTICAL MOVEMENT, FLOOR/PLATFORM LANDING & HEAD BONK
	// -----------------------------------------------------------------
	cand_vy_s = $signed({1'b0, screen_vy}) + next_vel_y;
	if (cand_vy_s < 9'sd0)
		cand_vy = 8'd0;
	else
		cand_vy = cand_vy_s[7:0];

	if (next_vel_y >= 5'sd0) begin
		// Moving down or standing: check left foot (+4) and right foot (+11) at feet row (+16)
		landed = is_solid(next_scene_idx, next_vx + 8'd4,  cand_vy + MARIO_H) ||
		         is_solid(next_scene_idx, next_vx + 8'd11, cand_vy + MARIO_H);

		if (landed) begin
			// Step back upward pixel-by-pixel if fast fall entered a solid tile
			if (is_solid(next_scene_idx, next_vx + 8'd4,  cand_vy + MARIO_H - 8'd1) ||
			    is_solid(next_scene_idx, next_vx + 8'd11, cand_vy + MARIO_H - 8'd1)) begin
				if (is_solid(next_scene_idx, next_vx + 8'd4,  cand_vy + MARIO_H - 8'd2) ||
				    is_solid(next_scene_idx, next_vx + 8'd11, cand_vy + MARIO_H - 8'd2))
					next_vy = cand_vy - 8'd2;
				else
					next_vy = cand_vy - 8'd1;
			end else begin
				next_vy = cand_vy;
			end
			final_vel_y    = 5'sd0;
			next_on_ground = 1'b1;
		end else begin
			// No floor under feet (in air or falling into a pit!)
			next_on_ground = 1'b0;
			if (cand_vy >= 8'd120) begin
				// Fell all the way down a pit -> respawn at left of current scene
				next_vx        = 8'd8;
				next_vy        = 8'd104 - MARIO_H; // Feet aligned with ground at vy = 104
				final_vel_y    = 5'sd0;
				next_on_ground = 1'b1;
			end else begin
				next_vy     = cand_vy;
				final_vel_y = next_vel_y;
			end
		end
	end else begin
		// Jumping upward: check head bonk at cand_vy + 1
		hit_head = is_solid(next_scene_idx, next_vx + 8'd4,  cand_vy + 8'd1) ||
		           is_solid(next_scene_idx, next_vx + 8'd11, cand_vy + 8'd1);
		next_on_ground = 1'b0;
		if (hit_head) begin
			next_vy     = screen_vy;
			final_vel_y = 5'sd0; // Stop upward motion on block hit
		end else begin
			next_vy     = cand_vy;
			final_vel_y = next_vel_y;
		end
	end
end

always @(posedge clk or negedge rst) begin
	if (!rst) begin
		prev_mario_x <= 9'd60;
		screen_vx    <= 8'd8;
		screen_vy    <= 8'd104 - MARIO_H; // 88 + 16 = 104 (top of ground)
		vel_y        <= 5'sd0;
		grav_div     <= 1'b0;
		on_ground    <= 1'b1;
		scene_idx    <= 3'd0;
	end else if (frame_tick) begin
		prev_mario_x <= mario_x;
		screen_vx    <= next_vx;
		screen_vy    <= next_vy;
		vel_y        <= final_vel_y;
		grav_div     <= next_grav_div;
		on_ground    <= next_on_ground;
		scene_idx    <= next_scene_idx;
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
scene2 u_scene2 (.vx(vx), .vy(vy), .color(scene2_color));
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
// MARIO COORDINATES & ORIGINAL 16x16 SPRITE ROM LOOKUP
// =========================================================================
wire [7:0] mario_vx = screen_vx;
wire [6:0] mario_vy = screen_vy[6:0];

wire in_box = (screen_vy < 8'd120) &&
              (vx >= mario_vx) &&
              (vx <  mario_vx + 8'd16) &&
              (vy >= mario_vy) &&
              (vy <  mario_vy + MARIO_H[6:0]);

wire [7:0] diff_x = vx - mario_vx;
wire [6:0] diff_y = vy - mario_vy;

wire [3:0] rel_x = diff_x[3:0];
wire [3:0] rel_y = diff_y[3:0];
wire [3:0] rom_x = left ? ~rel_x : rel_x;

wire [3:0] mario_color;
mario_sprite_rom_inline u_mario_rom (
	.frame_id ({2'b00, left}),
	.row (rel_y),
	.col (rom_x),
	.color_idx (mario_color)
);

wire draw_mario = in_box && (mario_color != 4'h0);

reg [23:0] mario_rgb;
always @(*) begin
	case (mario_color)
		4'h1: mario_rgb = 24'hD82800; // Mario Red
		4'h2: mario_rgb = 24'hFC9838; // Skin / Peach
		4'h3: mario_rgb = 24'h887000; // Hair / Boots Brown
		default: mario_rgb = 24'h5C94FC;
	endcase
end

wire [23:0] final_rgb = draw_mario ? mario_rgb : scene_rgb;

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

// LEDR[9:7] shows current scene (0..7), LEDR[6:0] shows write address bits
assign LEDR = {scene_idx, the_vga_draw_frame_write_mem_address[6:0]};

endmodule