module sensor_project (
    input  wire clk,
    input  wire rst,
    input  wire echo,
    input  wire pir_out,

    output wire trig,
    output wire led_object,
    output wire led_motion,
    output wire led_normal,
    output wire buzzer
);

    // Timing constants for 50 MHz clock
    localparam integer PERIOD_CYCLES = 3_000_000;
    localparam integer TRIG_CYCLES   = 500;
    localparam integer TIMEOUT       = 1_500_000;
    localparam integer MIN_ECHO      = 5800;
    localparam integer MAX_ECHO      = 58000;
    localparam integer BUZZ_HALF     = 6579;

    reg [21:0] period_count;
    reg [21:0] echo_count;
    reg [13:0] buzz_count;

    reg echo_meta, echo_sync, echo_prev;
    reg pir_meta, pir_sync;

    reg measuring;
    reg measurement_done;
    reg object_near;
    reg buzz_wave;

    wire alarm_enable;

    // Synchronize asynchronous sensor inputs
    always @(posedge clk) begin
        if (rst) begin
            echo_meta <= 1'b0;
            echo_sync <= 1'b0;
            echo_prev <= 1'b0;
            pir_meta  <= 1'b0;
            pir_sync  <= 1'b0;
        end else begin
            echo_meta <= echo;
            echo_sync <= echo_meta;
            echo_prev <= echo_sync;

            pir_meta  <= pir_out;
            pir_sync  <= pir_meta;
        end
    end

    // Generate a measurement period of 60 ms
    always @(posedge clk) begin
        if (rst)
            period_count <= 0;
        else if (period_count == PERIOD_CYCLES - 1)
            period_count <= 0;
        else
            period_count <= period_count + 1'b1;
    end

    // Generate 10 us ultrasonic trigger pulse
    assign trig = !rst &&
                  (period_count < TRIG_CYCLES);

    // Measure ultrasonic ECHO pulse width
    always @(posedge clk) begin
        if (rst) begin
            echo_count       <= 0;
            measuring        <= 1'b0;
            measurement_done <= 1'b0;
            object_near      <= 1'b0;

        end else if (period_count == PERIOD_CYCLES - 1) begin
            // Prepare for the next measurement
            echo_count       <= 0;
            measuring        <= 1'b0;
            measurement_done <= 1'b0;

        end else if (period_count == TIMEOUT) begin
            // Clear detection only if no echo completed
            if (!measurement_done)
                object_near <= 1'b0;

            measuring <= 1'b0;

        end else if ((period_count >= TRIG_CYCLES) &&
                     (period_count < TIMEOUT) &&
                     !measurement_done) begin

            // Detect rising edge of ECHO
            if (echo_sync && !echo_prev && !measuring) begin
                echo_count <= 1;
                measuring  <= 1'b1;

            end else if (measuring && echo_sync) begin
                echo_count <= echo_count + 1'b1;

            end else if (measuring && !echo_sync) begin
                // Detect falling edge of ECHO
                measuring        <= 1'b0;
                measurement_done <= 1'b1;

                // Detect objects between 2 and 20 cm
                object_near <= (echo_count >= MIN_ECHO) &&
                               (echo_count <= MAX_ECHO);
            end
        end
    end

    // OR logic: either sensor activates the buzzer
    assign alarm_enable = object_near || pir_sync;

    // Generate approximately 3.8 kHz buzzer tone
    always @(posedge clk) begin
        if (rst || !alarm_enable) begin
            buzz_count <= 0;
            buzz_wave  <= 1'b0;
        end else if (buzz_count == BUZZ_HALF - 1) begin
            buzz_count <= 0;
            buzz_wave  <= ~buzz_wave;
        end else begin
            buzz_count <= buzz_count + 1'b1;
        end
    end

    // LED outputs
    assign led_object = object_near;
    assign led_motion = pir_sync;
    assign led_normal = !alarm_enable;

    // Buzzer output
    assign buzzer = buzz_wave;

endmodule
