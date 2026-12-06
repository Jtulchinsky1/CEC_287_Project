module movement_fsm(
    input  wire       clk,
    input  wire       rst,
    input  wire       frame_tick,
    input  wire [2:0] KEY,
    input  wire [7:0] floor,
    input  wire       head_bonk,
    output reg  [8:0] mario_x,
    output reg  [7:0] mario_y,
    output reg        left,
    output reg  [2:0] frame
);

parameter START  = 4'd0,
          IDLE   = 4'd1,
          RIGHT  = 4'd2,
          LEFT   = 4'd3,
          JUMP   = 4'd4,
          JUMP_R = 4'd5,
          JUMP_L = 4'd6,
          FALL   = 4'd7,
          FALL_R = 4'd8,
          FALL_L = 4'd9;

reg [3:0] S;
reg [3:0] NS;
reg [7:0] velocity;
reg       gravity;

wire left_btn  = (KEY[2] == 1'b0 && KEY[0] == 1'b1);
wire right_btn = (KEY[0] == 1'b0 && KEY[2] == 1'b1);
wire jump_btn  = (KEY[1] == 1'b0);

always @(posedge clk or negedge rst) begin
    if (rst == 1'b0)
        S <= START;
    else if (frame_tick)
        S <= NS;
end

// Next-state combinational logic
always @(*) begin
    case(S)
        START: NS = IDLE;

        IDLE: begin
            if (jump_btn && right_btn && mario_y >= floor)
                NS = JUMP_R;
            else if (jump_btn && left_btn && mario_y >= floor)
                NS = JUMP_L;
            else if (jump_btn && mario_y >= floor)
                NS = JUMP;
            else if (mario_y < floor)
                NS = FALL;
            else if (right_btn)
                NS = RIGHT;
            else if (left_btn)
                NS = LEFT;
            else
                NS = IDLE;
        end

        RIGHT: begin
            if (jump_btn && right_btn && mario_y >= floor)
                NS = JUMP_R;
            else if (jump_btn && left_btn && mario_y >= floor)
                NS = JUMP_L;
            else if (jump_btn && mario_y >= floor)
                NS = JUMP;
            else if (mario_y < floor)
                NS = FALL_R;
            else if (right_btn)
                NS = RIGHT;
            else if (left_btn)
                NS = LEFT;
            else
                NS = IDLE;
        end

        LEFT: begin
            if (jump_btn && left_btn && mario_y >= floor)
                NS = JUMP_L;
            else if (jump_btn && right_btn && mario_y >= floor)
                NS = JUMP_R;
            else if (jump_btn && mario_y >= floor)
                NS = JUMP;
            else if (mario_y < floor)
                NS = FALL_L;
            else if (left_btn)
                NS = LEFT;
            else if (right_btn)
                NS = RIGHT;
            else
                NS = IDLE;
        end

        JUMP, JUMP_R, JUMP_L: begin
            if (head_bonk || velocity == 8'd0 || !jump_btn) begin
                if (right_btn)
                    NS = FALL_R;
                else if (left_btn)
                    NS = FALL_L;
                else
                    NS = FALL;
            end else begin
                if (right_btn)
                    NS = JUMP_R;
                else if (left_btn)
                    NS = JUMP_L;
                else
                    NS = JUMP;
            end
        end

        FALL, FALL_R, FALL_L: begin
            if (mario_y >= floor) begin
                if (right_btn)
                    NS = RIGHT;
                else if (left_btn)
                    NS = LEFT;
                else
                    NS = IDLE;
            end else begin
                if (right_btn)
                    NS = FALL_R;
                else if (left_btn)
                    NS = FALL_L;
                else
                    NS = FALL;
            end
        end

        default: NS = IDLE;
    endcase
end

// Position and jump physics logic
always @(posedge clk or negedge rst) begin
    if (rst == 1'b0) begin
        mario_x  <= 9'd60;
        mario_y  <= 8'd192;
        left     <= 1'b0;
        frame    <= 3'd0;
        velocity <= 8'd0;
        gravity  <= 1'b0;
    end else if (frame_tick) begin
        gravity <= ~gravity;
        case(S)
            START: begin
                mario_x  <= 9'd60;
                mario_y  <= 8'd192;
                left     <= 1'b0;
                frame    <= 3'd0;
                velocity <= 8'd0;
                gravity  <= 1'b0;
            end

            IDLE: begin
                if (mario_y >= floor)
                    mario_y <= floor;
                if (jump_btn && mario_y >= floor) begin
                    velocity <= 8'd8;
                    gravity  <= 1'b0;
                end else if (mario_y < floor) begin
                    velocity <= 8'd2;
                end else begin
                    velocity <= 8'd0;
                end
            end

            RIGHT: begin
                left    <= 1'b0;
                mario_x <= mario_x + 9'd2;
                if (mario_y >= floor)
                    mario_y <= floor;
                if (jump_btn && mario_y >= floor) begin
                    velocity <= 8'd8;
                    gravity  <= 1'b0;
                end else if (mario_y < floor) begin
                    velocity <= 8'd2;
                end else begin
                    velocity <= 8'd0;
                end
            end

            LEFT: begin
                left    <= 1'b1;
                mario_x <= mario_x - 9'd2;
                if (mario_y >= floor)
                    mario_y <= floor;
                if (jump_btn && mario_y >= floor) begin
                    velocity <= 8'd8;
                    gravity  <= 1'b0;
                end else if (mario_y < floor) begin
                    velocity <= 8'd2;
                end else begin
                    velocity <= 8'd0;
                end
            end

            JUMP: begin
                if (head_bonk) begin
                    velocity <= 8'd0;
                end else begin
                    if (mario_y > velocity)
                        mario_y <= mario_y - velocity;
                    else
                        mario_y <= 8'd0;

                    if (gravity && velocity > 8'd0)
                        velocity <= velocity - 8'd1;
                end
            end

            JUMP_R: begin
                left    <= 1'b0;
                mario_x <= mario_x + 9'd2;
                if (head_bonk) begin
                    velocity <= 8'd0;
                end else begin
                    if (mario_y > velocity)
                        mario_y <= mario_y - velocity;
                    else
                        mario_y <= 8'd0;

                    if (gravity && velocity > 8'd0)
                        velocity <= velocity - 8'd1;
                end
            end

            JUMP_L: begin
                left    <= 1'b1;
                mario_x <= mario_x - 9'd2;
                if (head_bonk) begin
                    velocity <= 8'd0;
                end else begin
                    if (mario_y > velocity)
                        mario_y <= mario_y - velocity;
                    else
                        mario_y <= 8'd0;

                    if (gravity && velocity > 8'd0)
                        velocity <= velocity - 8'd1;
                end
            end

            FALL: begin
                if (mario_y + velocity >= floor) begin
                    mario_y  <= floor;
                    velocity <= 8'd0;
                end else begin
                    mario_y <= mario_y + velocity;
                    if (gravity && velocity < 8'd8)
                        velocity <= velocity + 8'd1;
                end
            end

            FALL_R: begin
                left    <= 1'b0;
                mario_x <= mario_x + 9'd2;
                if (mario_y + velocity >= floor) begin
                    mario_y  <= floor;
                    velocity <= 8'd0;
                end else begin
                    mario_y <= mario_y + velocity;
                    if (gravity && velocity < 8'd8)
                        velocity <= velocity + 8'd1;
                end
            end

            FALL_L: begin
                left    <= 1'b1;
                mario_x <= mario_x - 9'd2;
                if (mario_y + velocity >= floor) begin
                    mario_y  <= floor;
                    velocity <= 8'd0;
                end else begin
                    mario_y <= mario_y + velocity;
                    if (gravity && velocity < 8'd8)
                        velocity <= velocity + 8'd1;
                end
            end

            default: begin
                if (mario_y >= floor)
                    mario_y <= floor;
                velocity <= 8'd0;
            end
        endcase
    end
end

endmodule