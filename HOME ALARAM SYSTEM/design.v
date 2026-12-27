
module password_door_system (

    input clk,
    input [15:0] sw,
    input [4:0] pb,

    output reg [7:0] Seven_Seg,
    output reg [3:0] digit,

    output [3:0] led,
    output Buzzer
);

    // Fixed password: 1234

    reg door;
    reg window1;
    reg window2;
    reg window3;

    reg success;
    reg failure;

    // Button connections:
    // pb[0] = Top push button = Submit
    // pb[1] = Bottom push button = Reset

    wire submit_clean;
    wire reset_clean;

    // Submit button debounce
    debounce db_submit (
        .clk(clk),
        .button_in(pb[0]),
        .button_out(submit_clean)
    );

    // Reset button debounce
    debounce db_reset (
        .clk(clk),
        .button_in(pb[1]),
        .button_out(reset_clean)
    );

    // Button edge detecextion
    reg submit_previous;
    reg reset_previous;

    wire submit_pulse;
    wire reset_pulse;

    assign submit_pulse = submit_clean & ~submit_previous;
    assign reset_pulse  = reset_clean & ~reset_previous;

    // LED output mapping
    // led[0] = Door
    // led[1] = Window 1
    // led[2] = Window 2
    // led[3] = Window 3

    assign led = {window3, window2, window1, door};

    // Buzzer output
    reg buzzer_signal;
    assign Buzzer = buzzer_signal;

    // Buzzer frequency counter
    reg [12:0] buzzer_count;

    // Initial values
    initial begin
        door = 0;
        window1 = 0;
        window2 = 0;
        window3 = 0;

        success = 0;
        failure = 0;

        submit_previous = 0;
        reset_previous = 0;

        buzzer_signal = 0;
        buzzer_count = 0;
    end

    // Store previous button values
    always @(posedge clk) begin
        submit_previous <= submit_clean;
        reset_previous <= reset_clean;
    end

    // -----------------------------------------
    // PASSWORD CHECKING
    // -----------------------------------------

    always @(posedge clk) begin

        if (reset_pulse) begin

            // Reset all outputs and status

            door <= 0;
            window1 <= 0;
            window2 <= 0;
            window3 <= 0;

            success <= 0;
            failure <= 0;

        end

        else if (submit_pulse && !success && !failure) begin

            // Check entered password against 1234

            if ((sw[15:12] == 4'd1) &&
                (sw[11:8]  == 4'd2) &&
                (sw[7:4]   == 4'd3) &&
                (sw[3:0]   == 4'd4)) begin

                // CORRECT PASSWORD

                door <= 1;
                window1 <= 1;
                window2 <= 1;
                window3 <= 1;

                success <= 1;
                failure <= 0;

            end

            else begin

                // WRONG PASSWORD

                door <= 0;
                window1 <= 0;
                window2 <= 0;
                window3 <= 0;

                success <= 0;
                failure <= 1;

            end

        end
    end

    // -----------------------------------------
    // BUZZER GENERATION: APPROXIMATELY 3.8 kHz
    // -----------------------------------------

    always @(posedge clk) begin

        if (reset_pulse) begin

            buzzer_count <= 0;
            buzzer_signal <= 0;

        end

        else if (failure) begin

            if (buzzer_count == 13'd6578) begin

                buzzer_count <= 0;
                buzzer_signal <= ~buzzer_signal;

            end

            else begin

                buzzer_count <= buzzer_count + 1'b1;

            end

        end

        else begin

            buzzer_count <= 0;
            buzzer_signal <= 0;

        end
    end

    // -----------------------------------------
    // SEVEN-SEGMENT DISPLAY REFRESH
    // -----------------------------------------

    reg [15:0] refresh_counter;

    initial refresh_counter = 0;

    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 1'b1;
    end

    reg [3:0] display_value;

    // Common-anode display:
    // Digit enable HIGH = ON
    // Segment LOW = ON

    always @(*) begin

        // Select one digit at a time

        case (refresh_counter[15:14])

            2'b00: begin
                digit = 4'b0001;
                display_value = sw[15:12];
            end

            2'b01: begin
                digit = 4'b0010;
                display_value = sw[11:8];
            end

            2'b10: begin
                digit = 4'b0100;
                display_value = sw[7:4];
            end

            2'b11: begin
                digit = 4'b1000;
                display_value = sw[3:0];
            end

            default: begin
                digit = 4'b0000;
                display_value = 4'h0;
            end

        endcase

        // Seven-segment decoder
        // Bit order: A, B, C, D, E, F, G, DP

        case (display_value)

            4'h0: Seven_Seg = 8'b11000000;
            4'h1: Seven_Seg = 8'b11111001;
            4'h2: Seven_Seg = 8'b10100100;
            4'h3: Seven_Seg = 8'b10110000;
            4'h4: Seven_Seg = 8'b10011001;
            4'h5: Seven_Seg = 8'b10010010;
            4'h6: Seven_Seg = 8'b10000010;
            4'h7: Seven_Seg = 8'b11111000;
            4'h8: Seven_Seg = 8'b10000000;
            4'h9: Seven_Seg = 8'b10010000;
            4'hA: Seven_Seg = 8'b10001000;
            4'hB: Seven_Seg = 8'b10000011;
            4'hC: Seven_Seg = 8'b11000110;
            4'hD: Seven_Seg = 8'b10100001;
            4'hE: Seven_Seg = 8'b10000110;
            4'hF: Seven_Seg = 8'b10001110;

            default: Seven_Seg = 8'b11111111;

        endcase

    end

endmodule


// =============================================
// DEBOUNCE MODULE
// =============================================

module debounce (

    input clk,
    input button_in,
    output reg button_out

);

    reg sync1;
    reg sync2;
    reg [19:0] count;

    initial begin
        sync1 = 0;
        sync2 = 0;
        button_out = 0;
        count = 0;
    end

    always @(posedge clk) begin

        // Synchronize push-button input
        sync1 <= button_in;
        sync2 <= sync1;

        // Check whether input is stable
        if (sync2 == button_out) begin

            count <= 0;

        end

        else if (count == 20'd499999) begin

            button_out <= sync2;
            count <= 0;

        end

        else begin

            count <= count + 1'b1;

        end

    end

endmodule
