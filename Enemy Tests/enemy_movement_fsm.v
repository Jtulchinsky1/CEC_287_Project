
module enemy_movement_fsm(input clk,
                  input rst,
                  input frame_tick,
                  output reg [8:0] goomba_x,
                  output reg [7:0] goomba_y,
                  output reg walk_flip);

parameter START        = 2'd0,
          PATROL_LEFT  = 2'd1,
          PATROL_RIGHT = 2'd2;

parameter [7:0] floor   = 8'd192;
parameter [8:0] START_X = 9'd220;
parameter [8:0] MIN_X   = 9'd120;
parameter [8:0] MAX_X   = 9'd260;

reg [1:0] S;
reg [1:0] NS;
reg [3:0] anim_cnt;

// =========================================================================
// BLOCK 1: Sequential State Register
// =========================================================================
always @(posedge clk or negedge rst) begin
	if (rst == 1'b0)
		S <= START;
	else if (frame_tick)
		S <= NS;
end

// =========================================================================
// BLOCK 2: Combinational Next-State Logic
// =========================================================================
always @(*) begin
	case (S)
		START: begin
			NS = PATROL_LEFT;
		end

		PATROL_LEFT: begin
			if (goomba_x <= MIN_X)
				NS = PATROL_RIGHT;
			else
				NS = PATROL_LEFT;
		end

		PATROL_RIGHT: begin
			if (goomba_x >= MAX_X)
				NS = PATROL_LEFT;
			else
				NS = PATROL_RIGHT;
		end

		default: begin
			NS = PATROL_LEFT;
		end
	endcase
end

// =========================================================================
// BLOCK 3: Sequential Datapath (Updates goomba_x, goomba_y, walk_flip)
// =========================================================================
always @(posedge clk or negedge rst) begin
	if (rst == 1'b0) begin
		goomba_x  <= START_X;
		goomba_y  <= floor;
		walk_flip <= 1'b0;
		anim_cnt  <= 4'd0;
	end
	else if (frame_tick) begin
		// Toggle walk_flip every 8 frames to animate Goomba's feet
		if (anim_cnt == 4'd7) begin
			anim_cnt  <= 4'd0;
			walk_flip <= ~walk_flip;
		end
		else begin
			anim_cnt <= anim_cnt + 4'd1;
		end

		case (S)
			START: begin
				goomba_x <= START_X;
				goomba_y <= floor;
			end

			PATROL_LEFT: begin
				goomba_y <= floor;
				if (goomba_x > MIN_X)
					goomba_x <= goomba_x - 9'd1;
			end

			PATROL_RIGHT: begin
				goomba_y <= floor;
				if (goomba_x < MAX_X)
					goomba_x <= goomba_x + 9'd1;
			end

			default: begin
				goomba_y <= floor;
			end
		endcase
	end
end

endmodule