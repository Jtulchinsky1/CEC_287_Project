// This module is the FSM that controls all of Mario's movement. It takes in a clock, reset, frame tick, the input keys to control Mario, Mario's
// x coordinates, y coordinates, the current frame of his walk, and if he is facing left or not.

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

// Initializes all of the states in the FSM.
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

// Sets bits of state, velocity, and gravity toggle.
reg [3:0] S;
reg [3:0] NS;
reg [7:0] velocity;
reg       gravity;

// Wires the button presses to variables so I don't have to type out the logic every time.
wire left_btn  = (KEY[2] == 1'b0 && KEY[0] == 1'b1);
wire right_btn = (KEY[0] == 1'b0 && KEY[2] == 1'b1);
wire jump_btn  = (KEY[1] == 1'b0);

// Only goes to the next state on frame tick not clock tick. This is so Mario doesn't fly across the screen.
always @(posedge clk or negedge rst) begin
    if (rst == 1'b0)
        S <= START;
    else if (frame_tick)
        S <= NS;
end

// Second always block dictating what state it goes to after what button is pressed.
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

        JUMP: begin
            // At the peak of the jump velocity will be zero so it sends it into FALL based on what button is pressed
            // Also cuts it short if jump button is unpressed
            if (head_bonk || velocity == 8'd0 || !jump_btn) begin
                if (right_btn)
                    NS = FALL_R;
                else if (left_btn)
                    NS = FALL_L;
                else
                    NS = FALL;
            end
            // If it is still jumping then changes direction based on button press.
            else begin
                if (right_btn)
                    NS = JUMP_R;
                else if (left_btn)
                    NS = JUMP_L;
                else
                    NS = JUMP;
            end
        end

        JUMP_R: begin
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

        JUMP_L: begin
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

        FALL: begin
            // Land back on ground when mario_y reaches the floor
            if (mario_y >= floor) begin
                if (right_btn)
                    NS = RIGHT;
                else if (left_btn)
                    NS = LEFT;
                else
                    NS = IDLE;
            end
            // If mario_y is still in the air then it goes back into fall.
            else begin
                if (right_btn)
                    NS = FALL_R;
                else if (left_btn)
                    NS = FALL_L;
                else
                    NS = FALL;
            end
        end

        FALL_R: begin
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

        FALL_L: begin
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

// Third always block, sets the outputs including marios x and y position
always @(posedge clk or negedge rst) begin
    // At reset set everything to its defaults
    if (rst == 1'b0) begin
        mario_x  <= 9'd60;
        mario_y  <= 8'd192;
        left     <= 1'b0;
        frame    <= 3'd0;
        velocity <= 8'd0;
        gravity  <= 1'b0;
    end else if (frame_tick) begin
        // Sets gravity to 0 to double the jump frames.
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
                    // Velocity is set to a number and that dictates how long Mario is in the air for.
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
                // Moves Mario by adding 2 to his x position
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
                // Moves Mario by adding 2 to his x position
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

            // Jumping moves mario up by subtracting the velocity from the y position
            // Then it subtracts 1 from velocity every time gravity is high.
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

            // Falling works by cehcking if mario is at the floor and then lower mario down
            // by adding to the y position.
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
```[cite: 1]