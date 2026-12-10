// This module is a ROM lookup table that stores the 12x12 pixel art for the Goomba.
// It takes in the current row and column inside the sprite box and outputs a 4-bit color ID.
module goomba_sprite_rom (
    input  wire [3:0] row,
    input  wire [3:0] col,
    output reg  [3:0] color_id
);

	 // Holds one 12-pixel row at a time (4 bits per pixel).
    // 0 = clear, 1 = red-brown cap, 2 = tan body, 3 = dark brown, 4 = white eyes
    reg [47:0] row_bits;

	 //sets the pattern row by row
    always @(*) begin
        case (row)
            4'd0:  row_bits = 48'h000001100000; // tip of head (2px)
            4'd1:  row_bits = 48'h000011110000; // Upper part of head (4px)
            4'd2:  row_bits = 48'h000111111000; // Mid-upper slope (6px)
            4'd3:  row_bits = 48'h001331133100; // Eyebrows (8px)
            4'd4:  row_bits = 48'h011431134110; // Upper eyes (10px)
            4'd5:  row_bits = 48'h111432234111; // lower eyes (12px)
            4'd6:  row_bits = 48'h111122221111; // bottom edge of head (12px)
            4'd7:  row_bits = 48'h000022220000; // neck (4px)
            4'd8:  row_bits = 48'h000022220000; // Compact torso (4px)
            4'd9:  row_bits = 48'h003322223330; // Upper feet (offset stride)
            4'd10: row_bits = 48'h033330033330; // Mid feet
            4'd11: row_bits = 48'h003300003330; // Bottom of feet (flush on surface)
            default: row_bits = 48'h000000000000;
        endcase

		  // Slices out the 4-bit color ID for the requested column (0 is leftmost, 11 is rightmost).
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