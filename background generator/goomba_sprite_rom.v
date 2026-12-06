module goomba_sprite_rom (
    input  wire [3:0] row,
    input  wire [3:0] col,
    output reg  [3:0] color_id
);

    // 12x12 Goomba: Sharp triangular cap (rows 0..6), tiny torso (row 8), feet (rows 9..11)
    // 0 = Transparent, 1 = Red-Brown Cap, 2 = Tan Stem/Face, 3 = Dark Brown Brows/Pupils/Feet, 4 = White Eyes
    reg [47:0] row_bits;

    always @(*) begin
        case (row)
            4'd0:  row_bits = 48'h000001100000; // Pointed triangular tip (2px)
            4'd1:  row_bits = 48'h000011110000; // Upper triangle slope (4px)
            4'd2:  row_bits = 48'h000111111000; // Mid-upper slope (6px)
            4'd3:  row_bits = 48'h001331133100; // Slanted brows along triangle edge (8px)
            4'd4:  row_bits = 48'h011431134110; // Expanding triangle + upper eyes (10px)
            4'd5:  row_bits = 48'h111432234111; // Wide triangle base + lower eyes (12px)
            4'd6:  row_bits = 48'h111122221111; // Sharp flat triangle bottom edge (12px)
            4'd7:  row_bits = 48'h000022220000; // Pinched neck (4px)
            4'd8:  row_bits = 48'h000022220000; // Compact torso (4px)
            4'd9:  row_bits = 48'h003322223330; // Upper feet (offset stride)
            4'd10: row_bits = 48'h033330033330; // Mid feet
            4'd11: row_bits = 48'h003300003330; // Bottom soles (flush on surface)
            default: row_bits = 48'h000000000000;
        endcase

        case (col)
            4'd0:  color_id = row_bits[47:44];
            4'd1:  color_id = row_bits[43:40];
            4'd2:  color_id = row_bits[39:36];
            4'd3:  color_id = row_bits[35:32];
            4'd4:  color_id = row_bits[31:28];
            4'd5:  color_id = row_bits[27:24];
            4'd6:  color_id = row_bits[23:20];
            4'd7:  color_id = row_bits[19:16];
            4'd8:  color_id = row_bits[15:12];
            4'd9:  color_id = row_bits[11:8];
            4'd10: color_id = row_bits[7:4];
            4'd11: color_id = row_bits[3:0];
            default: color_id = 4'h0;
        endcase
    end

endmodule