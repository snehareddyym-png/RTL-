
module bcd_7segment (
    input wire clk,
    input wire [15:0] BCDin,
    output reg [7:0] Seven_Segment,
    output reg [3:0] digit
);

    reg [15:0] refresh_count = 0;
    reg [1:0] select = 0;
    reg [3:0] current_bcd;

    // Refresh each digit every 1 millisecond
    always @(posedge clk) begin
        if (refresh_count == 49999) begin
            refresh_count <= 0;
            select <= select + 1'b1;
        end
        else begin
            refresh_count <= refresh_count + 1'b1;
        end
    end

    // Select one of the four BCD input groups
    // EDGE Artix-7 digit enables are active HIGH
    always @(*) begin
        current_bcd = 4'b0000;
        digit = 4'b0000;

        case (select)
            2'b00: begin
                current_bcd = BCDin[3:0];
                digit = 4'b1000; // Rightmost digit
            end

            2'b01: begin
                current_bcd = BCDin[7:4];
                digit = 4'b0100;
            end

            2'b10: begin
                current_bcd = BCDin[11:8];
                digit = 4'b0010;
            end

            2'b11: begin
                current_bcd = BCDin[15:12];
                digit = 4'b0001; // Leftmost digit
            end
        endcase
    end

    // Convert BCD value into seven-segment pattern
    // Segment outputs are active LOW
    // Bit order: DP, G, F, E, D, C, B, A
    always @(*) begin
        case (current_bcd)
            4'b0000: Seven_Segment = 8'b11000000;
            4'b0001: Seven_Segment = 8'b11111001;
            4'b0010: Seven_Segment = 8'b10100100;
            4'b0011: Seven_Segment = 8'b10110000;
            4'b0100: Seven_Segment = 8'b10011001;
            4'b0101: Seven_Segment = 8'b10010010;
            4'b0110: Seven_Segment = 8'b10000010;
            4'b0111: Seven_Segment = 8'b11111000;
            4'b1000: Seven_Segment = 8'b10000000;
            4'b1001: Seven_Segment = 8'b10010000;
            default: Seven_Segment = 8'b11111111;
        endcase
    end

endmodule
