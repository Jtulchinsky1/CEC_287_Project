module movement_fsm(input clk,
					input rst,
					input frame_tick,
					input wire [2:0]KEY,
					output reg [8:0] mario_x,
					output reg left,
					output reg [2:0] frame);
					
parameter  START = 3'd0,
			  IDLE = 3'd1,
			  RIGHT = 3'd2,
			  LEFT = 3'd3;
			  
			  
reg [2:0] S;
reg [2:0] NS;

always @(posedge clk or negedge rst) begin
	if (rst == 1'b0)
		S <= START;
	else if (frame_tick)
		S <= NS;
end


// Second always block dictating what state it goes to after what button is pressed.
always @(*) begin

	case(S)
			
			START: begin
				NS = IDLE;
			end
			
			IDLE: begin
				if (KEY[0] == 1'b0 && KEY[2] == 1'b1) 
					NS = RIGHT;
				
				else if (KEY[2] == 1'b0 && KEY[0] == 1'b1) 
					NS = LEFT;
				
				else 
					NS = IDLE;
			end
			RIGHT: begin
				if(KEY[0] == 1'b0 && KEY[2] == 1'b1) 
					NS = RIGHT;
				 
				else 
					NS = IDLE;
			end	
			LEFT: begin
				if(KEY[2] == 1'b0 && KEY[0] == 1'b1) 
					NS = LEFT;
				
				else 
					NS = IDLE;
			end
			default: begin
				NS = IDLE;
			end
		endcase
end

// Third always block, sets the outputs of marios x and y position 
always @(posedge clk or negedge rst) begin
		if(rst == 1'b0) begin
			mario_x <= 9'd60;
			left <= 1'b0;
			frame <= 3'd0;
		end
		else if (frame_tick) begin
			case(S)
				START: begin
					mario_x <= 9'd60;
					left <= 1'b0;
				
				end
				IDLE: begin
				
				
				end
				RIGHT: begin
					left <= 1'b0;
					mario_x <= mario_x + 9'd2;
				
				end
				
				LEFT: begin
				left <= 1'b1;
				mario_x <= mario_x - 9'd2;
				
				end
				default: begin
				end
			endcase
		end
	end
endmodule
					
			
	