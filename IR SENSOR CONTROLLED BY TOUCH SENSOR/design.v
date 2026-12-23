`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.12.2026 10:48:19
// Design Name: 
// Module Name: touchirsensors
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module touch_ir_top (

    input  wire clk,
    input  wire reset,

    input  wire touch_in,
    input  wire ir_out,

    output wire led,
    output wire Buzzer

);

    // --------------------------------
    // Parameters
    // --------------------------------

    localparam integer DEBOUNCE_COUNT = 1000000;

    // 50 MHz / (2 * 3800 Hz) approximately 6579
    localparam integer BUZZER_COUNT = 6578;

    // --------------------------------
    // Synchronizer registers
    // --------------------------------

    reg touch_meta = 1'b0;
    reg touch_sync = 1'b0;

    reg ir_meta = 1'b1;
    reg ir_sync = 1'b1;

    // --------------------------------
    // System control registers
    // --------------------------------

    reg system_enable = 1'b0;

    reg touch_stable = 1'b0;

    reg [19:0] debounce_counter = 0;

    // --------------------------------
    // Buzzer registers
    // --------------------------------

    reg [12:0] buzzer_counter = 0;
    reg buzzer_tone = 1'b0;

    // --------------------------------
    // 1. Synchronize sensor inputs
    // --------------------------------

    always @(posedge clk) begin

        if (reset) begin

            touch_meta <= 1'b0;
            touch_sync <= 1'b0;

            ir_meta <= 1'b1;
            ir_sync <= 1'b1;

        end

        else begin

            touch_meta <= touch_in;
            touch_sync <= touch_meta;

            ir_meta <= ir_out;
            ir_sync <= ir_meta;

        end

    end

    // --------------------------------
    // 2. Touch debounce and toggle
    // --------------------------------

    always @(posedge clk) begin

        if (reset) begin

            debounce_counter <= 0;
            touch_stable <= 1'b0;
            system_enable <= 1'b0;

        end

        else begin

            if (touch_sync != touch_stable) begin

                if (debounce_counter == DEBOUNCE_COUNT - 1) begin

                    debounce_counter <= 0;

                    touch_stable <= touch_sync;

                    // Toggle only on rising edge
                    if (touch_sync == 1'b1) begin

                        system_enable <= ~system_enable;

                    end

                end

                else begin

                    debounce_counter <= debounce_counter + 1'b1;

                end

            end

            else begin

                debounce_counter <= 0;

            end

        end

    end

    // --------------------------------
    // 3. Obstacle detection
    // FC-51 active LOW
    // --------------------------------

    wire obstacle_detected;

    assign obstacle_detected = ~ir_sync;

    // --------------------------------
    // 4. Alarm enable condition
    // --------------------------------

    wire alarm_active;

    assign alarm_active = system_enable & obstacle_detected;

    // --------------------------------
    // 5. Generate buzzer tone
    // Approximately 3.8 kHz
    // --------------------------------

    always @(posedge clk) begin

        if (reset || !alarm_active) begin

            buzzer_counter <= 0;
            buzzer_tone <= 1'b0;

        end

        else begin

            if (buzzer_counter == BUZZER_COUNT) begin

                buzzer_counter <= 0;
                buzzer_tone <= ~buzzer_tone;

            end

            else begin

                buzzer_counter <= buzzer_counter + 1'b1;

            end

        end

    end

    // --------------------------------
    // 6. Final outputs
    // --------------------------------

    assign led = alarm_active;

    assign Buzzer = alarm_active & buzzer_tone;

endmodule
