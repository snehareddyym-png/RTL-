
module buzzer (
    input  wire clk,
    output reg  buzzer
);

    // EDGE Artix-7 onboard clock = 50 MHz
    // Buzzer frequency = 3.8 kHzF

    reg [31:0] tone_count = 0;
    reg [31:0] beep_count = 0;
    reg tone_enable = 0;

    // Generate approximately 3.8 kHz
    // 50 MHz / (2 * 3800) = 6579

    always @(posedge clk) begin

        if (tone_count == 6578) begin
            tone_count <= 0;
            tone_enable <= ~tone_enable;
        end
        else begin
            tone_count <= tone_count + 1;
        end

        // One second ON, one second OFF
        if (beep_count == 99999999) begin
            beep_count <= 0;
        end
        else begin
            beep_count <= beep_count + 1;
        end

        if (beep_count < 50000000)
            buzzer <= tone_enable;
        else
            buzzer <= 1'b0;

    end

endmodule
