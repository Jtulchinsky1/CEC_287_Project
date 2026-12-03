module mario_sprite_rom_inline (
    input  wire [2:0] frame_id,
    input  wire [3:0] row,
    input  wire [3:0] col,
    output wire [3:0] color_idx
);

    reg [63:0] row_pixels;

    always @(*) begin
        case ({frame_id, row})
            // FRAME 0: Standing
            {3'd0, 4'd0}: row_pixels = 64'h0001111110000000;
            {3'd0, 4'd1}: row_pixels = 64'h0011111111110000;
            {3'd0, 4'd2}: row_pixels = 64'h0033322232000000;
            {3'd0, 4'd3}: row_pixels = 64'h0323222232220000;
            {3'd0, 4'd4}: row_pixels = 64'h0323322223222000;
            {3'd0, 4'd5}: row_pixels = 64'h0332222233330000;
            {3'd0, 4'd6}: row_pixels = 64'h0002222222000000;
            {3'd0, 4'd7}: row_pixels = 64'h0033133300000000;
            {3'd0, 4'd8}: row_pixels = 64'h0333133133300000;
            {3'd0, 4'd9}: row_pixels = 64'h3333111133330000;
            {3'd0, 4'd10}: row_pixels = 64'h2231211213220000;
            {3'd0, 4'd11}: row_pixels = 64'h2221111112220000;
            {3'd0, 4'd12}: row_pixels = 64'h2211111111220000;
            {3'd0, 4'd13}: row_pixels = 64'h0011100111000000;
            {3'd0, 4'd14}: row_pixels = 64'h0333000033300000;
            {3'd0, 4'd15}: row_pixels = 64'h3333000033330000;

            // FRAME 1: walk frame 1
            {3'd1, 4'd0}: row_pixels = 64'h0001111110000000;
            {3'd1, 4'd1}: row_pixels = 64'h0011111111110000;
            {3'd1, 4'd2}: row_pixels = 64'h0033322232000000;
            {3'd1, 4'd3}: row_pixels = 64'h0323222232220000;
            {3'd1, 4'd4}: row_pixels = 64'h0323322223222000;
            {3'd1, 4'd5}: row_pixels = 64'h0332222233330000;
            {3'd1, 4'd6}: row_pixels = 64'h0002222222000000;
            {3'd1, 4'd7}: row_pixels = 64'h0001133110000000;
            {3'd1, 4'd8}: row_pixels = 64'h0033111133220000;
            {3'd1, 4'd9}: row_pixels = 64'h0223111213220000;
            {3'd1, 4'd10}: row_pixels = 64'h0221111111000000;
            {3'd1, 4'd11}: row_pixels = 64'h0011111111100000;
            {3'd1, 4'd12}: row_pixels = 64'h0111100011130000;
            {3'd1, 4'd13}: row_pixels = 64'h3330000003330000;
            {3'd1, 4'd14}: row_pixels = 64'h3333000003330000;
            {3'd1, 4'd15}: row_pixels = 64'h0000000000000000;

            default: row_pixels = 64'h0000000000000000;
        endcase
    end

    wire [5:0] bit_offset = {~col, 2'b11};
    assign color_idx = row_pixels[bit_offset -: 4];

endmodule