
`timescale 1ns / 1ps

module tempbuzzer (

    input wire clk,
    input wire vauxp7,
    input wire vauxn7,

    output wire wifi_txd,

    output reg buzzer = 1'b0

);

    // =========================================
    // 1. TEMPERATURE LIMIT
    // =========================================

    localparam [11:0] TEMP_LIMIT = 12'd311;

    // =========================================
    // 2. XADC SIGNALS
    // =========================================

    wire [15:0] adc_data;
    wire eoc, drdy;
    wire [4:0] channel;

    wire [15:0] vauxp;
    wire [15:0] vauxn;

    reg [11:0] temperature_adc = 12'd0;
    reg temp_valid = 1'b0;

    reg [12:0] buzzer_count = 13'd0;

    assign vauxp = {8'b0, vauxp7, 7'b0};
    assign vauxn = {8'b0, vauxn7, 7'b0};

    wire den = eoc && (channel == 5'h17);

    // =========================================
    // 3. XADC CONFIGURATION
    // =========================================

    XADC #(

        .INIT_40(16'h9000),
        .INIT_41(16'h2EF0),
        .INIT_42(16'h0400),

        .INIT_48(16'h0001),
        .INIT_49(16'h0080),
        .INIT_4A(16'h0000),
        .INIT_4B(16'h0080),
        .INIT_4C(16'h0000),
        .INIT_4D(16'h0000),
        .INIT_4E(16'h0000),
        .INIT_4F(16'h0000)

    )

    XADC_INST (

        .DADDR(7'h17),
        .DCLK(clk),
        .DEN(den),
        .DI(16'h0000),
        .DWE(1'b0),

        .DO(adc_data),
        .DRDY(drdy),
        .EOC(eoc),
        .CHANNEL(channel),

        .RESET(1'b0),
        .CONVST(1'b0),
        .CONVSTCLK(1'b0),

        .VAUXP(vauxp),
        .VAUXN(vauxn),

        .VP(1'b0),
        .VN(1'b0),

        .ALM(),
        .BUSY(),
        .EOS(),
        .JTAGBUSY(),
        .JTAGLOCKED(),
        .JTAGMODIFIED(),
        .OT()

    );

    // =========================================
    // 4. READ TEMPERATURE
    // =========================================

    always @(posedge clk) begin

        if (drdy) begin

            temperature_adc <= adc_data[15:4];
            temp_valid <= 1'b1;

        end

    end

    // =========================================
    // 5. BUZZER CONTROL
    // =========================================

    always @(posedge clk) begin

        if (!temp_valid ||
            temperature_adc < TEMP_LIMIT) begin

            buzzer <= 1'b0;
            buzzer_count <= 13'd0;

        end

        else begin

            if (buzzer_count == 13'd6578) begin

                buzzer_count <= 13'd0;
                buzzer <= ~buzzer;

            end

            else begin

                buzzer_count <= buzzer_count + 1'b1;

            end

        end

    end

    // =========================================
    // 6. TEMPERATURE CONVERSION
    // =========================================

    wire [23:0] temperature_scaled;

    wire [15:0] temperature_tenths;

    assign temperature_scaled =
        temperature_adc * 24'd3300;

    assign temperature_tenths =
        temperature_scaled / 24'd4096;

    // =========================================
    // 7. ESP8266 WIFI MODULE
    // =========================================

    esp8266_hello #(

        .CLK_HZ(50000000),
        .BAUD(115200),
        .SIM_FAST(0)

    )

    WIFI_INST (

        .clk(clk),

        .temperature_tenths(temperature_tenths),

        .temp_valid(temp_valid),

        .tx(wifi_txd)

    );

endmodule
