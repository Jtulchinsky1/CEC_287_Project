module movement_fsm(
    input  wire       clk,
    input  wire       rst,
    input  wire       frame_tick,
    input  wire [2:0] KEY,
    output reg  [8:0] mario_x,
    output reg        left,
    output reg  [2:0] frame,
    output reg        next_scene
);

    parameter START = 3'd0,
              IDLE  = 3'd1,
              RIGHT = 3'd2,
              LEFT  = 3'd3;

    reg [2:0] S;
    reg [2:0] NS;

    always @(posedge clk or negedge rst) begin
        if (rst == 1'b0)
            S <= START;
        else if (frame_tick)
            S <= NS;
    end

    // Next-state combinational logic
    always @(*) begin
        case (S)
            START: NS = IDLE;

            IDLE: begin
                if (KEY[0] == 1'b0 && KEY[2] == 1'b1)
                    NS = RIGHT;
                else if (KEY[2] == 1'b0 && KEY[0] == 1'b1)
                    NS = LEFT;
                else
                    NS = IDLE;
            end

            RIGHT: begin
                if (KEY[0] == 1'b0 && KEY[2] == 1'b1)
                    NS = RIGHT;
                else
                    NS = IDLE;
            end

            LEFT: begin
                if (KEY[2] == 1'b0 && KEY[0] == 1'b1)
                    NS = LEFT;
                else
                    NS = IDLE;
            end

            default: NS = IDLE;
        endcase
    end

    // Position and screen-edge wrap logic (320 logical width = 160 virtual pixels)
    always @(posedge clk or negedge rst) begin
        if (rst == 1'b0) begin
            mario_x    <= 9'd16;
            left       <= 1'b0;
            frame      <= 3'd0;
            next_scene <= 1'b0;
        end else if (frame_tick) begin
            next_scene <= 1'b0;
            case (S)
                START: begin
                    mario_x <= 9'd16;
                    left    <= 1'b0;
                end

                IDLE: begin
                end

                RIGHT: begin
                    left <= 1'b0;
                    // Right edge of 160-wide screen is 320 in 320-wide logical space
                    if (mario_x >= 9'd318) begin
                        mario_x    <= 9'd0;
                        next_scene <= 1'b1;
                    end else begin
                        mario_x <= mario_x + 9'd2;
                    end
                end

                LEFT: begin
                    left <= 1'b1;
                    // Prevent wrapping off the left edge
                    if (mario_x >= 9'd2)
                        mario_x <= mario_x - 9'd2;
                    else
                        mario_x <= 9'd0;
                end

                default: begin
                end
            endcase
        end else begin
            next_scene <= 1'b0;
        end
    end

endmodule
					
			
	