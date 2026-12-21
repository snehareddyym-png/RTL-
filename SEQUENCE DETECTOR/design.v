
`timescale 1ns / 1ps

module seq_1001_mealy (

    input  wire       clk,
    input  wire       reset,
    input  wire [3:0] sw,

    output reg  [3:0] led = 4'b0000,
    output reg        buzzer = 1'b0

);

    // ============================================
    // 1. FSM STATE DECLARATION
    // ============================================

    localparam [1:0]
        IDLE     = 2'b00,
        DETECTED = 2'b01,
        ERROR    = 2'b10;

    reg [1:0] current_state = IDLE;
    reg [1:0] next_state;

    // ============================================
    // 2. SWITCH INPUT SYNCHRONIZATION
    // ============================================

    reg [3:0] sw_sync1 = 4'b0000;
    reg [3:0] sw_sync2 = 4'b0000;

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            sw_sync1 <= 4'b0000;
            sw_sync2 <= 4'b0000;
        end
        else begin
            sw_sync1 <= sw;
            sw_sync2 <= sw_sync1;
        end

    end

    // ============================================
    // 3. FSM STATE REGISTER
    // ============================================

    always @(posedge clk or posedge reset) begin

        if (reset)
            current_state <= IDLE;

        else
            current_state <= next_state;

    end

    // ============================================
    // 4. FSM NEXT STATE LOGIC
    // ============================================

    always @(*) begin

        next_state = IDLE;

        case (current_state)

            IDLE: begin

                if (sw_sync2 == 4'b1001)
                    next_state = DETECTED;
                else
                    next_state = ERROR;

            end

            DETECTED: begin

                if (sw_sync2 == 4'b1001)
                    next_state = DETECTED;
                else
                    next_state = ERROR;

            end

            ERROR: begin

                if (sw_sync2 == 4'b1001)
                    next_state = DETECTED;
                else
                    next_state = ERROR;

            end

            default: begin
                next_state = IDLE;
            end

        endcase

    end

    // ============================================
    // 5. LED CONTROL
    // ============================================

    always @(*) begin

        if (current_state == DETECTED)
            led = 4'b1001;

        else
            led = 4'b0000;

    end

    // ============================================
    // 6. BUZZER CONTROL
    // 50 MHz clock
    // Approximately 3.8 kHz output
    // ============================================

    reg [12:0] buzzer_count = 13'd0;

    always @(posedge clk or posedge reset) begin

        if (reset) begin

            buzzer_count <= 13'd0;
            buzzer       <= 1'b0;

        end

        else if (current_state == DETECTED) begin

            if (buzzer_count == 13'd6578) begin

                buzzer_count <= 13'd0;
                buzzer       <= ~buzzer;

            end
            else begin

                buzzer_count <= buzzer_count + 1'b1;

            end

        end

        else begin

            buzzer_count <= 13'd0;
            buzzer       <= 1'b0;

        end

    end

endmodule
