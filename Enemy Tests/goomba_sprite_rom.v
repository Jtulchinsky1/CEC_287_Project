
module goomba_sprite_rom (
    input  wire [3:0] row,
    input  wire [3:0] col,
    output reg  [3:0] color_id
);

    reg [63:0] row_bits;

    always @(*) begin
        case (row)
            4'd0:  row_bits = 64'h0000001111000000;
            4'd1:  row_bits = 64'h0000011111100000;
            4'd2:  row_bits = 64'h0000111111110000;
            4'd3:  row_bits = 64'h0001111111111000;
            4'd4:  row_bits = 64'h0011331111331100;
            4'd5:  row_bits = 64'h0111233113321110;
            4'd6:  row_bits = 64'h0111232332321110;
            4'd7:  row_bits = 64'h1111232112321111;
            4'd8:  row_bits = 64'h1111222112221111;
            4'd9:  row_bits = 64'h1111111111111111;
            4'd10: row_bits = 64'h0111122222211110;
            4'd11: row_bits = 64'h0000222222220000;
            4'd12: row_bits = 64'h0000222222220000;
            4'd13: row_bits = 64'h0033332222333300;
            4'd14: row_bits = 64'h0333333003333330;
            4'd15: row_bits = 64'h0033330000333300;
            default: row_bits = 64'h0000000000000000;
        endcase

        case (col)
            4'd0:  color_id = row_bits[63:60];
            4'd1:  color_id = row_bits[59:56];
            4'd2:  color_id = row_bits[55:52];
            4'd3:  color_id = row_bits[51:48];
            4'd4:  color_id = row_bits[47:44];
            4'd5:  color_id = row_bits[43:40];
            4'd6:  color_id = row_bits[39:36];
            4'd7:  color_id = row_bits[35:32];
            4'd8:  color_id = row_bits[31:28];
            4'd9:  color_id = row_bits[27:24];
            4'd10: color_id = row_bits[23:20];
            4'd11: color_id = row_bits[19:16];
            4'd12: color_id = row_bits[15:12];
            4'd13: color_id = row_bits[11:8];
            4'd14: color_id = row_bits[7:4];
            4'd15: color_id = row_bits[3:0];
            default: color_id = 4'h0;
        endcase
    end

endmodule