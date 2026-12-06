// scenes.v - Complete 8-Scene World 1-1 Progression (12x12 scaled blocks)

// =========================================================================
// SCENE 1: World 1-1 Opening (Hill, Clouds, Question/Brick Cluster)
// =========================================================================
module scene1 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      BLOCK_GOLD  = 24'hFC9838,
                      BLOCK_BRN   = 24'h9C4A00,
                      CLOUD_WHITE = 24'hFCFCFC,
                      HILL_GREEN  = 24'h00A800,
                      BLACK       = 24'h000000;

    wire [7:0] cluster_x = vx - 8'd68;

    always @(*) begin
        color = SKY_BLUE;

        // Background Hill
        if (vy >= 7'd88 && vy < 7'd104) begin
            if (vx >= (8'd10 + (7'd104 - vy)) && vx <= (8'd42 - (7'd104 - vy)))
                color = HILL_GREEN;
        end

        // Clouds
        if ((vy >= 7'd16 && vy < 7'd24 && vx >= 8'd24 && vx < 8'd48) ||
            (vy >= 7'd12 && vy < 7'd16 && vx >= 8'd30 && vx < 8'd42) ||
            (vy >= 7'd20 && vy < 7'd28 && vx >= 8'd112 && vx < 8'd144) ||
            (vy >= 7'd16 && vy < 7'd20 && vx >= 8'd120 && vx < 8'd136))
            color = CLOUD_WHITE;

        // Low Floating Blocks Row (vy: 68..79, 12x12)
        if (vy >= 7'd68 && vy < 7'd80) begin
            if (vx >= 8'd36 && vx < 8'd48) begin
                if (vx == 8'd36 || vx == 8'd47 || vy == 7'd68 || vy == 7'd79) color = BLACK;
                else color = BLOCK_GOLD;
            end else if (vx >= 8'd68 && vx < 8'd128) begin
                if (cluster_x == 8'd0  || cluster_x == 8'd11 ||
                    cluster_x == 8'd12 || cluster_x == 8'd23 ||
                    cluster_x == 8'd24 || cluster_x == 8'd35 ||
                    cluster_x == 8'd36 || cluster_x == 8'd47 ||
                    cluster_x == 8'd48 || cluster_x == 8'd59 ||
                    vy == 7'd68 || vy == 7'd79)
                    color = BLACK;
                else if ((cluster_x >= 8'd12 && cluster_x < 8'd24) ||
                         (cluster_x >= 8'd36 && cluster_x < 8'd48))
                    color = BLOCK_GOLD;
                else
                    color = BLOCK_BRN;
            end
        end

        // High "?" Block (vy: 34..45, vx: 92..103)
        if (vy >= 7'd34 && vy < 7'd46 && vx >= 8'd92 && vx < 8'd104) begin
            if (vx == 8'd92 || vx == 8'd103 || vy == 7'd34 || vy == 7'd45) color = BLACK;
            else color = BLOCK_GOLD;
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 2: Warp Pipe Alley (Short, Medium, and Tall Pipes)
// =========================================================================
module scene2_v2 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      PIPE_GREEN  = 24'h00A800,
                      PIPE_LIGHT  = 24'h80D010,
                      PIPE_DARK   = 24'h005800,
                      CLOUD_WHITE = 24'hFCFCFC,
                      BLACK       = 24'h000000;

    always @(*) begin
        color = SKY_BLUE;

        // Clouds
        if ((vy >= 7'd18 && vy < 7'd26 && vx >= 8'd32 && vx < 8'd64) ||
            (vy >= 7'd14 && vy < 7'd18 && vx >= 8'd40 && vx < 8'd56))
            color = CLOUD_WHITE;

        // Pipe 1: Short (vx: 20..37, top vy = 88)
        if (vy >= 7'd88 && vy < 7'd94 && vx >= 8'd20 && vx <= 8'd37) begin
            if (vx == 8'd20 || vx == 8'd37 || vy == 7'd88 || vy == 7'd93) color = BLACK;
            else if (vx <= 8'd24) color = PIPE_LIGHT;
            else if (vx >= 8'd33) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd94 && vy < 7'd104 && vx >= 8'd22 && vx <= 8'd35) begin
            if (vx == 8'd22 || vx == 8'd35) color = BLACK;
            else if (vx <= 8'd25) color = PIPE_LIGHT;
            else if (vx >= 8'd32) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Pipe 2: Medium (vx: 68..85, top vy = 80)
        if (vy >= 7'd80 && vy < 7'd86 && vx >= 8'd68 && vx <= 8'd85) begin
            if (vx == 8'd68 || vx == 8'd85 || vy == 7'd80 || vy == 7'd85) color = BLACK;
            else if (vx <= 8'd72) color = PIPE_LIGHT;
            else if (vx >= 8'd81) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd86 && vy < 7'd104 && vx >= 8'd70 && vx <= 8'd83) begin
            if (vx == 8'd70 || vx == 8'd83) color = BLACK;
            else if (vx <= 8'd73) color = PIPE_LIGHT;
            else if (vx >= 8'd80) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Pipe 3: Tall (vx: 116..133, top vy = 72)
        if (vy >= 7'd72 && vy < 7'd78 && vx >= 8'd116 && vx <= 8'd133) begin
            if (vx == 8'd116 || vx == 8'd133 || vy == 7'd72 || vy == 7'd77) color = BLACK;
            else if (vx <= 8'd120) color = PIPE_LIGHT;
            else if (vx >= 8'd129) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd78 && vy < 7'd104 && vx >= 8'd118 && vx <= 8'd131) begin
            if (vx == 8'd118 || vx == 8'd131) color = BLACK;
            else if (vx <= 8'd121) color = PIPE_LIGHT;
            else if (vx >= 8'd128) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 3: First Pit & Floating Brick Bridge
// =========================================================================
module scene3 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      PIPE_GREEN  = 24'h00A800,
                      PIPE_LIGHT  = 24'h80D010,
                      PIPE_DARK   = 24'h005800,
                      BLOCK_BRN   = 24'h9C4A00,
                      CLOUD_WHITE = 24'hFCFCFC,
                      BLACK       = 24'h000000;

    wire [7:0] bridge_x = vx - 8'd84;

    always @(*) begin
        color = SKY_BLUE;

        // Cloud
        if ((vy >= 7'd16 && vy < 7'd24 && vx >= 8'd96 && vx < 8'd128) ||
            (vy >= 7'd12 && vy < 7'd16 && vx >= 8'd104 && vx < 8'd120))
            color = CLOUD_WHITE;

        // Tall Warp Pipe before Pit (vx: 44..61, top vy = 72)
        if (vy >= 7'd72 && vy < 7'd78 && vx >= 8'd44 && vx <= 8'd61) begin
            if (vx == 8'd44 || vx == 8'd61 || vy == 7'd72 || vy == 7'd77) color = BLACK;
            else if (vx <= 8'd48) color = PIPE_LIGHT;
            else if (vx >= 8'd57) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd78 && vy < 7'd104 && vx >= 8'd46 && vx <= 8'd59) begin
            if (vx == 8'd46 || vx == 8'd59) color = BLACK;
            else if (vx <= 8'd49) color = PIPE_LIGHT;
            else if (vx >= 8'd56) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Floating Brick Bridge over Pit (vy: 60..71, vx: 84..119 -> three 12x12 blocks)
        if (vy >= 7'd60 && vy < 7'd72 && vx >= 8'd84 && vx < 8'd120) begin
            if (bridge_x == 8'd0  || bridge_x == 8'd11 ||
                bridge_x == 8'd12 || bridge_x == 8'd23 ||
                bridge_x == 8'd24 || bridge_x == 8'd35 ||
                vy == 7'd60 || vy == 7'd71)
                color = BLACK;
            else
                color = BLOCK_BRN;
        end

        // Ground with Pit Gap (vx: 88..107 is open pit)
        if (vy >= 7'd104 && (vx < 8'd88 || vx >= 8'd108)) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 4: Second Pit & High Brick Run
// =========================================================================
module scene4 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      BLOCK_GOLD  = 24'hFC9838,
                      BLOCK_BRN   = 24'h9C4A00,
                      HILL_GREEN  = 24'h00A800,
                      BLACK       = 24'h000000;

    wire [7:0] high_x = vx - 8'd64;

    always @(*) begin
        color = SKY_BLUE;

        // Small Hill on Right
        if (vy >= 7'd92 && vy < 7'd104) begin
            if (vx >= (8'd112 + (7'd104 - vy)) && vx <= (8'd144 - (7'd104 - vy)))
                color = HILL_GREEN;
        end

        // Low "?" Block after Pit (vy: 68..79, vx: 48..59)
        if (vy >= 7'd68 && vy < 7'd80 && vx >= 8'd48 && vx < 8'd60) begin
            if (vx == 8'd48 || vx == 8'd59 || vy == 7'd68 || vy == 7'd79) color = BLACK;
            else color = BLOCK_GOLD;
        end

        // High Row of 6 Brick Blocks (vy: 34..45, vx: 64..135)
        if (vy >= 7'd34 && vy < 7'd46 && vx >= 8'd64 && vx < 8'd136) begin
            if (high_x == 8'd0  || high_x == 8'd11 ||
                high_x == 8'd12 || high_x == 8'd23 ||
                high_x == 8'd24 || high_x == 8'd35 ||
                high_x == 8'd36 || high_x == 8'd47 ||
                high_x == 8'd48 || high_x == 8'd59 ||
                high_x == 8'd60 || high_x == 8'd71 ||
                vy == 7'd34 || vy == 7'd45)
                color = BLACK;
            else
                color = BLOCK_BRN;
        end

        // Ground with Second Pit (vx: 20..39 is open pit)
        if (vy >= 7'd104 && (vx < 8'd20 || vx >= 8'd40)) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 5: Double Brick & "?" Block Tiers
// =========================================================================
module scene5 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      BLOCK_GOLD  = 24'hFC9838,
                      BLOCK_BRN   = 24'h9C4A00,
                      CLOUD_WHITE = 24'hFCFCFC,
                      BLACK       = 24'h000000;

    wire [7:0] top_x = vx - 8'd24;
    wire [7:0] bot_x = vx - 8'd96;

    always @(*) begin
        color = SKY_BLUE;

        // Cloud
        if ((vy >= 7'd14 && vy < 7'd22 && vx >= 8'd104 && vx < 8'd136) ||
            (vy >= 7'd10 && vy < 7'd14 && vx >= 8'd112 && vx < 8'd128))
            color = CLOUD_WHITE;

        // High Tier: Brick - Brick - Brick - "?" (vy: 34..45, vx: 24..71)
        if (vy >= 7'd34 && vy < 7'd46 && vx >= 8'd24 && vx < 8'd72) begin
            if (top_x == 8'd0  || top_x == 8'd11 ||
                top_x == 8'd12 || top_x == 8'd23 ||
                top_x == 8'd24 || top_x == 8'd35 ||
                top_x == 8'd36 || top_x == 8'd47 ||
                vy == 7'd34 || vy == 7'd45)
                color = BLACK;
            else if (top_x >= 8'd36)
                color = BLOCK_GOLD;
            else
                color = BLOCK_BRN;
        end

        // Low "?" Block under High Tier (vy: 68..79, vx: 60..71)
        if (vy >= 7'd68 && vy < 7'd80 && vx >= 8'd60 && vx < 8'd72) begin
            if (vx == 8'd60 || vx == 8'd71 || vy == 7'd68 || vy == 7'd79) color = BLACK;
            else color = BLOCK_GOLD;
        end

        // Right Pair of Brick Blocks (vy: 68..79, vx: 96..119)
        if (vy >= 7'd68 && vy < 7'd80 && vx >= 8'd96 && vx < 8'd120) begin
            if (bot_x == 8'd0  || bot_x == 8'd11 ||
                bot_x == 8'd12 || bot_x == 8'd23 ||
                vy == 7'd68 || vy == 7'd79)
                color = BLACK;
            else
                color = BLOCK_BRN;
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 6: Twin Brick Pyramids & Center Pit
// =========================================================================
module scene6 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      BLOCK_BRN   = 24'h9C4A00,
                      BLACK       = 24'h000000;

    always @(*) begin
        color = SKY_BLUE;

        // Left Ascending Pyramid (4 steps of 12x12, vx: 16..63, vy: 56..103)
        if (vy >= 7'd56 && vy < 7'd104 && vx >= 8'd16 && vx < 8'd64) begin
            if ((vx >= 8'd52) ||
                (vx >= 8'd40 && vy >= 7'd68) ||
                (vx >= 8'd28 && vy >= 7'd80) ||
                (vx >= 8'd16 && vy >= 7'd92)) begin
                if (vx == 8'd16 || vx == 8'd27 ||
                    vx == 8'd28 || vx == 8'd39 ||
                    vx == 8'd40 || vx == 8'd51 ||
                    vx == 8'd52 || vx == 8'd63 ||
                    vy == 7'd56 || vy == 7'd67 ||
                    vy == 7'd68 || vy == 7'd79 ||
                    vy == 7'd80 || vy == 7'd91 ||
                    vy == 7'd92 || vy == 7'd103)
                    color = BLACK;
                else
                    color = BLOCK_BRN;
            end
        end

        // Right Descending Pyramid (4 steps of 12x12, vx: 96..143, vy: 56..103)
        if (vy >= 7'd56 && vy < 7'd104 && vx >= 8'd96 && vx < 8'd144) begin
            if ((vx < 8'd108) ||
                (vx < 8'd120 && vy >= 7'd68) ||
                (vx < 8'd132 && vy >= 7'd80) ||
                (vx < 8'd144 && vy >= 7'd92)) begin
                if (vx == 8'd96  || vx == 8'd107 ||
                    vx == 8'd108 || vx == 8'd119 ||
                    vx == 8'd120 || vx == 8'd131 ||
                    vx == 8'd132 || vx == 8'd143 ||
                    vy == 7'd56 || vy == 7'd67 ||
                    vy == 7'd68 || vy == 7'd79 ||
                    vy == 7'd80 || vy == 7'd91 ||
                    vy == 7'd92 || vy == 7'd103)
                    color = BLACK;
                else
                    color = BLOCK_BRN;
            end
        end

        // Ground with Center Pit between Pyramids (vx: 68..91 is open pit)
        if (vy >= 7'd104 && (vx < 8'd68 || vx >= 8'd92)) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 7: Final Warp Pipes & Brick Row
// =========================================================================
module scene7 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      PIPE_GREEN  = 24'h00A800,
                      PIPE_LIGHT  = 24'h80D010,
                      PIPE_DARK   = 24'h005800,
                      BLOCK_GOLD  = 24'hFC9838,
                      BLOCK_BRN   = 24'h9C4A00,
                      CLOUD_WHITE = 24'hFCFCFC,
                      BLACK       = 24'h000000;

    wire [7:0] row_x = vx - 8'd56;

    always @(*) begin
        color = SKY_BLUE;

        // Cloud
        if ((vy >= 7'd18 && vy < 7'd26 && vx >= 8'd48 && vx < 8'd80) ||
            (vy >= 7'd14 && vy < 7'd18 && vx >= 8'd56 && vx < 8'd72))
            color = CLOUD_WHITE;

        // Left Pipe (vx: 20..37, top vy = 86)
        if (vy >= 7'd86 && vy < 7'd92 && vx >= 8'd20 && vx <= 8'd37) begin
            if (vx == 8'd20 || vx == 8'd37 || vy == 7'd86 || vy == 7'd91) color = BLACK;
            else if (vx <= 8'd24) color = PIPE_LIGHT;
            else if (vx >= 8'd33) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd92 && vy < 7'd104 && vx >= 8'd22 && vx <= 8'd35) begin
            if (vx == 8'd22 || vx == 8'd35) color = BLACK;
            else if (vx <= 8'd25) color = PIPE_LIGHT;
            else if (vx >= 8'd32) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // 4-Block Row: Brick - Brick - "?" - Brick (vy: 68..79, vx: 56..103)
        if (vy >= 7'd68 && vy < 7'd80 && vx >= 8'd56 && vx < 8'd104) begin
            if (row_x == 8'd0  || row_x == 8'd11 ||
                row_x == 8'd12 || row_x == 8'd23 ||
                row_x == 8'd24 || row_x == 8'd35 ||
                row_x == 8'd36 || row_x == 8'd47 ||
                vy == 7'd68 || vy == 7'd79)
                color = BLACK;
            else if (row_x >= 8'd24 && row_x < 8'd36)
                color = BLOCK_GOLD;
            else
                color = BLOCK_BRN;
        end

        // Right Pipe (vx: 122..139, top vy = 86)
        if (vy >= 7'd86 && vy < 7'd92 && vx >= 8'd122 && vx <= 8'd139) begin
            if (vx == 8'd122 || vx == 8'd139 || vy == 7'd86 || vy == 7'd91) color = BLACK;
            else if (vx <= 8'd126) color = PIPE_LIGHT;
            else if (vx >= 8'd135) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd92 && vy < 7'd104 && vx >= 8'd124 && vx <= 8'd137) begin
            if (vx == 8'd124 || vx == 8'd137) color = BLACK;
            else if (vx <= 8'd127) color = PIPE_LIGHT;
            else if (vx >= 8'd134) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 8: Final Stairs, Flagpole, and End-of-Level Castle
// =========================================================================
module scene8 (
    input  wire [7:0]  vx,
    input  wire [6:0]  vy,
    output reg  [23:0] color
);
    localparam [23:0] SKY_BLUE    = 24'h5C94FC,
                      GROUND_BRN  = 24'hC84C0C,
                      GROUND_TAN  = 24'hFCB48C,
                      BLOCK_BRN   = 24'h9C4A00,
                      FLAG_GREEN  = 24'h00A800,
                      POLE_WHITE  = 24'hFCFCFC,
                      BLACK       = 24'h000000;

    always @(*) begin
        color = SKY_BLUE;

        // Ascending Brick Staircase (4 steps of 12x12, vx: 8..55, vy: 56..103)
        if (vy >= 7'd56 && vy < 7'd104 && vx >= 8'd8 && vx < 8'd56) begin
            if ((vx >= 8'd44) ||
                (vx >= 8'd32 && vy >= 7'd68) ||
                (vx >= 8'd20 && vy >= 7'd80) ||
                (vx >= 8'd8  && vy >= 7'd92)) begin
                if (vx == 8'd8  || vx == 8'd19 ||
                    vx == 8'd20 || vx == 8'd31 ||
                    vx == 8'd32 || vx == 8'd43 ||
                    vx == 8'd44 || vx == 8'd55 ||
                    vy == 7'd56 || vy == 7'd67 ||
                    vy == 7'd68 || vy == 7'd79 ||
                    vy == 7'd80 || vy == 7'd91 ||
                    vy == 7'd92 || vy == 7'd103)
                    color = BLACK;
                else
                    color = BLOCK_BRN;
            end
        end

        // Flagpole Base Block (vx: 74..85, vy: 92..103 -> 12x12)
        if (vy >= 7'd92 && vy < 7'd104 && vx >= 8'd74 && vx < 8'd86) begin
            if (vx == 8'd74 || vx == 8'd85 || vy == 7'd92 || vy == 7'd103) color = BLACK;
            else color = BLOCK_BRN;
        end

        // Flagpole Shaft & Top Finial (vx: 79..80, vy: 28..91)
        if (vy >= 7'd28 && vy < 7'd92 && vx >= 8'd79 && vx <= 8'd80)
            color = POLE_WHITE;
        if (vy >= 7'd24 && vy < 7'd28 && vx >= 8'd78 && vx <= 8'd81)
            color = FLAG_GREEN;

        // Green Flag (vx: 67..78, vy: 30..39)
        if (vy >= 7'd30 && vy < 7'd40 && vx >= 8'd67 && vx < 8'd79)
            color = FLAG_GREEN;

        // Castle on Right (vx: 112..143, vy: 68..103)
        if (vy >= 7'd68 && vy < 7'd104 && vx >= 8'd112 && vx < 8'd144) begin
            if (vy < 7'd72) begin
                if (vx[2] == 1'b0) color = BLOCK_BRN;
            end else if (vy >= 7'd88 && vx >= 8'd124 && vx < 8'd132) begin
                color = BLACK;
            end else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) begin
                color = BLACK;
            end else begin
                color = BLOCK_BRN;
            end
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104) color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) color = BLACK;
            else color = GROUND_BRN;
        end
    end
endmodule