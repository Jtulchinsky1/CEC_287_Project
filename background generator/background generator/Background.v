module Background (
    input  wire        clk,
    input  wire        rst,
    input  wire [1:0]  scene_id,     // 0 = scene1, 1 = scene2, 2 = scene3
    output reg  [14:0] mem_address,
    output reg  [23:0] mem_data,
    output reg         write_pixel,
    output wire        bg_busy
);

    localparam V_WIDTH  = 8'd160;
    localparam V_HEIGHT = 7'd120;

    reg [7:0] vx;
    reg [6:0] vy;
    reg [1:0] prev_scene_id;

    // Instantiate all scenes from scenes.v
    wire [23:0] s1_color, s2_color, s3_color;
    scene1 u_scene1 (.vx(vx), .vy(vy), .color(s1_color));
    scene2 u_scene2 (.vx(vx), .vy(vy), .color(s2_color));
    scene3 u_scene3 (.vx(vx), .vy(vy), .color(s3_color));

    reg [23:0] active_color;
    always @(*) begin
        case (scene_id)
            2'd0:    active_color = s1_color;
            2'd1:    active_color = s2_color;
            2'd2:    active_color = s3_color;
            default: active_color = s1_color;
        endcase
    end

    reg [1:0] state;
    localparam STATE_SETUP = 2'd0,
               STATE_PULSE = 2'd1,
               STATE_HOLD  = 2'd2,
               STATE_DONE  = 2'd3;

    assign bg_busy = (state != STATE_DONE);

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            state         <= STATE_SETUP;
            vx            <= 8'd0;
            vy            <= 7'd0;
            prev_scene_id <= scene_id;
            mem_address   <= 15'd0;
            mem_data      <= 24'h5C94FC;
            write_pixel   <= 1'b0;
        end else if (scene_id != prev_scene_id) begin
            // Scene changed: restart full redraw from (0, 0)
            prev_scene_id <= scene_id;
            vx            <= 8'd0;
            vy            <= 7'd0;
            write_pixel   <= 1'b0;
            state         <= STATE_SETUP;
        end else begin
            case (state)
                STATE_SETUP: begin
                    write_pixel <= 1'b0;
                    if (vx < V_WIDTH) begin
                        mem_address <= (vx * 15'd120) + {8'd0, vy};
                        mem_data    <= active_color;
                        state       <= STATE_PULSE;
                    end else begin
                        state       <= STATE_DONE;
                    end
                end

                STATE_PULSE: begin
                    write_pixel <= 1'b1;
                    state       <= STATE_HOLD;
                end

                STATE_HOLD: begin
                    write_pixel <= 1'b0;
                    if (vy == V_HEIGHT - 7'd1) begin
                        vy <= 7'd0;
                        vx <= vx + 8'd1;
                    end else begin
                        vy <= vy + 7'd1;
                    end
                    state <= STATE_SETUP;
                end

                STATE_DONE: begin
                    write_pixel <= 1'b0;
                end

                default: state <= STATE_SETUP;
            endcase
        end
    end

endmodule