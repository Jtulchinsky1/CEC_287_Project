// scenes.v - Holds all Mario scene modules in one file

// =========================================================================
// SCENE 1: World 1-1 Opening (Hills, Clouds, Question/Brick Blocks, Ground)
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

    always @(*) begin
        color = SKY_BLUE;

        // Background Hill (Left side, rising from ground at vy = 104)
        if (vy >= 7'd88 && vy < 7'd104) begin
            if (vx >= (8'd10 + (7'd104 - vy)) && vx <= (8'd42 - (7'd104 - vy)))
                color = HILL_GREEN;
        end

        // Clouds
        if ((vy >= 7'd16 && vy < 7'd24 && vx >= 8'd24 && vx < 8'd48) ||
            (vy >= 7'd12 && vy < 7'd16 && vx >= 8'd30 && vx < 8'd42) ||
            (vy >= 7'd20 && vy < 7'd28 && vx >= 8'd112 && vx < 8'd144) ||
            (vy >= 7'd16 && vy < 7'd20 && vx >= 8'd120 && vx < 8'd136)) begin
            color = CLOUD_WHITE;
        end

        // Low Floating Blocks Row (vy: 72..79, 8x8 virtual pixel tiles)
        if (vy >= 7'd72 && vy < 7'd80) begin
            // Single "?" Block (vx: 40..47)
            if (vx >= 8'd40 && vx < 8'd48) begin
                if (vx == 8'd40 || vx == 8'd47 || vy == 7'd72 || vy == 7'd79)
                    color = BLACK;
                else
                    color = BLOCK_GOLD;
            end
            // Brick-?-Brick-?-Brick Cluster (vx: 72..111)
            else if (vx >= 8'd72 && vx < 8'd112) begin
                if (vx[2:0] == 3'd0 || vx[2:0] == 3'd7 || vy == 7'd72 || vy == 7'd79)
                    color = BLACK;
                else if ((vx >= 8'd80 && vx < 8'd88) || (vx >= 8'd96 && vx < 8'd104))
                    color = BLOCK_GOLD; // "?" blocks
                else
                    color = BLOCK_BRN;  // Brick blocks
            end
        end

        // High "?" Block above cluster (vy: 40..47, vx: 88..95)
        if (vy >= 7'd40 && vy < 7'd48 && vx >= 8'd88 && vx < 8'd96) begin
            if (vx == 8'd88 || vx == 8'd95 || vy == 7'd40 || vy == 7'd47)
                color = BLACK;
            else
                color = BLOCK_GOLD;
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104)
                color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3]))
                color = BLACK;
            else
                color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 2: Warp Pipes, Floating Blocks, and a Pit
// =========================================================================
module scene2 (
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

    always @(*) begin
        color = SKY_BLUE;

        // Cloud
        if ((vy >= 7'd18 && vy < 7'd26 && vx >= 8'd56 && vx < 8'd88) ||
            (vy >= 7'd14 && vy < 7'd18 && vx >= 8'd64 && vx < 8'd80))
            color = CLOUD_WHITE;

        // Short Warp Pipe on Left (vx: 24..41, top at vy = 86)
        if (vy >= 7'd86 && vy < 7'd92 && vx >= 8'd24 && vx <= 8'd41) begin
            if (vx == 8'd24 || vx == 8'd41 || vy == 7'd86 || vy == 7'd91) color = BLACK;
            else if (vx <= 8'd28) color = PIPE_LIGHT;
            else if (vx >= 8'd37) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd92 && vy < 7'd104 && vx >= 8'd26 && vx <= 8'd39) begin
            if (vx == 8'd26 || vx == 8'd39) color = BLACK;
            else if (vx <= 8'd29) color = PIPE_LIGHT;
            else if (vx >= 8'd36) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Taller Warp Pipe before the Pit (vx: 68..85, top at vy = 76)
        if (vy >= 7'd76 && vy < 7'd82 && vx >= 8'd68 && vx <= 8'd85) begin
            if (vx == 8'd68 || vx == 8'd85 || vy == 7'd76 || vy == 7'd81) color = BLACK;
            else if (vx <= 8'd72) color = PIPE_LIGHT;
            else if (vx >= 8'd81) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end else if (vy >= 7'd82 && vy < 7'd104 && vx >= 8'd70 && vx <= 8'd83) begin
            if (vx == 8'd70 || vx == 8'd83) color = BLACK;
            else if (vx <= 8'd73) color = PIPE_LIGHT;
            else if (vx >= 8'd80) color = PIPE_DARK;
            else color = PIPE_GREEN;
        end

        // Floating Brick Bridge over the Pit (vy: 64..71, vx: 96..119)
        if (vy >= 7'd64 && vy < 7'd72 && vx >= 8'd96 && vx < 8'd120) begin
            if (vx[2:0] == 3'd0 || vx[2:0] == 3'd7 || vy == 7'd64 || vy == 7'd71)
                color = BLACK;
            else
                color = BLOCK_BRN;
        end

        // Ground with a Pit Gap (vx: 96..111 is open pit)
        if (vy >= 7'd104 && (vx < 8'd96 || vx >= 8'd112)) begin
            if (vy == 7'd104)
                color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3]))
                color = BLACK;
            else
                color = GROUND_BRN;
        end
    end
endmodule

// =========================================================================
// SCENE 3: End-of-Level Stairs, Flagpole, and Castle
// =========================================================================
module scene3 (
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

        // Ascending Brick Staircase (4 steps, each 8x8 virtual pixels, vx: 16..47)
        if (vy >= 7'd72 && vy < 7'd104 && vx >= 8'd16 && vx < 8'd48) begin
            if ((vx >= 8'd40) ||
                (vx >= 8'd32 && vy >= 7'd80) ||
                (vx >= 8'd24 && vy >= 7'd88) ||
                (vx >= 8'd16 && vy >= 7'd96)) begin
                if (vx[2:0] == 3'd0 || vx[2:0] == 3'd7 || vy[2:0] == 3'd0 || vy[2:0] == 3'd7)
                    color = BLACK;
                else
                    color = BLOCK_BRN;
            end
        end

        // Flagpole Base Block (vx: 76..83, vy: 96..103)
        if (vy >= 7'd96 && vy < 7'd104 && vx >= 8'd76 && vx < 8'd84) begin
            if (vx == 8'd76 || vx == 8'd83 || vy == 7'd96 || vy == 7'd103)
                color = BLACK;
            else
                color = BLOCK_BRN;
        end

        // Flagpole Shaft & Top Finial (vx: 79..80, vy: 32..95)
        if (vy >= 7'd32 && vy < 7'd96 && vx >= 8'd79 && vx <= 8'd80)
            color = POLE_WHITE;
        if (vy >= 7'd28 && vy < 7'd32 && vx >= 8'd78 && vx <= 8'd81)
            color = FLAG_GREEN;

        // Green Flag (vx: 67..78, vy: 34..43)
        if (vy >= 7'd34 && vy < 7'd44 && vx >= 8'd67 && vx < 8'd79)
            color = FLAG_GREEN;

        // Castle on Right (vx: 112..143, vy: 68..103)
        if (vy >= 7'd68 && vy < 7'd104 && vx >= 8'd112 && vx < 8'd144) begin
            // Battlements at top (vy: 68..71)
            if (vy < 7'd72) begin
                if (vx[2] == 1'b0)
                    color = BLOCK_BRN;
            end
            // Castle Doorway (vx: 124..131, vy: 88..103)
            else if (vy >= 7'd88 && vx >= 8'd124 && vx < 8'd132) begin
                color = BLACK;
            end
            // Castle Brick Body
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3])) begin
                color = BLACK;
            end else begin
                color = BLOCK_BRN;
            end
        end

        // Solid Ground (vy: 104..119)
        if (vy >= 7'd104) begin
            if (vy == 7'd104)
                color = GROUND_TAN;
            else if (vy[2:0] == 3'd0 || (vx[2:0] == 3'd0 && !vy[3]) || (vx[2:0] == 3'd4 && vy[3]))
                color = BLACK;
            else
                color = GROUND_BRN;
        end
    end
endmodule