
`timescale 1ns / 1ps

module esp8266_hello #(
    parameter CLK_HZ = 50000000,
    parameter BAUD = 115200,
    parameter SIM_FAST = 0
)(
    input wire clk,
    input wire [15:0] temperature_tenths,
    input wire temp_valid,
    output wire tx
);

    localparam [15:0] CRLF = {8'd13, 8'd10};
    localparam [7:0] QUOTE = 8'h22;

    localparam [7:0] LOOP_HERE = 8'd3;
    localparam [7:0] REPEAT = 8'd2;

    // =========================================
    // TEMPERATURE DIGITS
    // =========================================

    wire [15:0] safe_temperature;

    assign safe_temperature =
        !temp_valid ? 16'd0 :
        (temperature_tenths > 16'd9999 ?
         16'd9999 : temperature_tenths);

    wire [7:0] digit_1000;
    wire [7:0] digit_100;
    wire [7:0] digit_10;
    wire [7:0] digit_1;

    assign digit_1000 =
        8'd48 + ((safe_temperature / 16'd1000) % 10);

    assign digit_100 =
        8'd48 + ((safe_temperature / 16'd100) % 10);

    assign digit_10 =
        8'd48 + ((safe_temperature / 16'd10) % 10);

    assign digit_1 =
        8'd48 + (safe_temperature % 10);

    // =========================================
    // WAIT FUNCTION
    // =========================================

    function [15:0] WAIT_100MS;
        input [7:0] n;
        begin
            WAIT_100MS = {8'd1,n};
        end
    endfunction

    // =========================================
    // TEXT LENGTH FUNCTION
    // =========================================

    function integer text_length;
        input [8*2048-1:0] s;
        integer k;
        begin
            text_length = 0;
            for (k=0; k<2048; k=k+1)
                if (s[8*k +: 8] != 8'h00)
                    text_length = k+1;
        end
    endfunction

    // =========================================
    // DECIMAL FUNCTION
    // =========================================

    function [23:0] dec3;
        input integer n;
        reg [7:0] h,t,o;
        begin
            h = 8'd48 + n/100;
            t = 8'd48 + (n/10)%10;
            o = 8'd48 + n%10;
            dec3 = {h,t,o};
        end
    endfunction

    // =========================================
    // HTML WEBPAGE
    // =========================================

    localparam PAGE = {
        "HTTP/1.1 200 OK",CRLF,
        "Content-Type: text/html; charset=utf-8",CRLF,
        "Connection: close",CRLF,
        CRLF,

        "<html><head>",

        "<meta name=",QUOTE,
        "viewport",QUOTE,
        " content=",QUOTE,
        "width=device-width,initial-scale=1",QUOTE,">",

        "<meta http-equiv=",QUOTE,
        "refresh",QUOTE,
        " content=",QUOTE,
        "1",QUOTE,">",

        "<title>FPGA Temperature</title>",

        "</head>",

        "<body style=",QUOTE,
        "font-family:Arial;text-align:center;",
        "background:#eef5ff;padding:30px",QUOTE,">",

        "<h1>EDGE Artix-7</h1>",
        "<h2>LM35 Temperature Monitoring</h2>",

        "<h1>Temperature: ",

        8'hF1,8'hF2,8'hF3,".",8'hF4,

        " &deg;C</h1>",

        "<p>Live temperature monitoring</p>",

        "<p>Automatic refresh every second</p>",

        "</body></html>"
    };

    localparam PAGE_LEN = text_length(PAGE);

    // =========================================
    // CONNECTION 0
    // =========================================

    localparam SERVE_0 = {
        "AT+CIPSEND=0,",
        dec3(PAGE_LEN),
        CRLF,
        WAIT_100MS(1),
        PAGE,
        WAIT_100MS(5),
        "AT+CIPCLOSE=0",
        CRLF,
        WAIT_100MS(5)
    };

    // =========================================
    // CONNECTION 1
    // =========================================

    localparam SERVE_1 = {
        "AT+CIPSEND=1,",
        dec3(PAGE_LEN),
        CRLF,
        WAIT_100MS(1),
        PAGE,
        WAIT_100MS(5),
        "AT+CIPCLOSE=1",
        CRLF,
        WAIT_100MS(5)
    };

    // =========================================
    // ESP8266 INITIALIZATION
    // =========================================

    localparam SCRIPT = {

        "AT+RST",CRLF,
        WAIT_100MS(30),

        "ATE0",CRLF,
        WAIT_100MS(5),

        "AT+CWMODE=2",CRLF,
        WAIT_100MS(10),

        "AT+CWSAP=",
        QUOTE,"EDGE-FPGA",QUOTE,",",
        QUOTE,"12345678",QUOTE,
        ",5,3",
        CRLF,

        WAIT_100MS(30),

        "AT+CIPMUX=1",CRLF,
        WAIT_100MS(10),

        "AT+CIPSERVER=1,80",CRLF,
        WAIT_100MS(10),

        LOOP_HERE,

        SERVE_0,
        SERVE_1,

        REPEAT
    };

    localparam ROM_LEN = text_length(SCRIPT);

    // =========================================
    // SCRIPT ROM
    // =========================================

    reg [7:0] ROM [1:ROM_LEN];

    integer k;

    initial begin
        for (k=1; k<=ROM_LEN; k=k+1)
            ROM[k] = SCRIPT[8*(ROM_LEN-k) +: 8];
    end

    // =========================================
    // UART TIMING
    // =========================================

    localparam BIT_CLKS = CLK_HZ/BAUD;

    localparam T100 =
        SIM_FAST ? CLK_HZ/100000 : CLK_HZ/10;

    localparam T_MAX =
        (T100 > BIT_CLKS) ? T100 : BIT_CLKS;

    localparam FETCH = 2'd0;
    localparam SEND_BITS = 2'd1;
    localparam WAITING = 2'd2;

    reg [1:0] state = WAITING;

    reg [$clog2(ROM_LEN+2)-1:0] pos = 1;

    reg [$clog2(ROM_LEN+2)-1:0] loop_start = 1;

    reg [$clog2(T_MAX+1)-1:0] timer = 0;

    reg [7:0] ticks_left = 8'd10;

    reg [3:0] bit_no = 4'd0;

    reg [9:0] frame = 10'b1111111111;

    reg tx_i = 1'b1;

    wire [7:0] c;

    assign c = ROM[pos];

    // =========================================
    // DYNAMIC TEMPERATURE REPLACEMENT
    // =========================================

    reg [7:0] output_byte;

    always @(*) begin
        case (c)

            8'hF1: output_byte = digit_1000;
            8'hF2: output_byte = digit_100;
            8'hF3: output_byte = digit_10;
            8'hF4: output_byte = digit_1;

            default: output_byte = c;

        endcase
    end

    // =========================================
    // UART TRANSMISSION
    // =========================================

    always @(posedge clk) begin

        case (state)

            FETCH: begin

                if (c == 8'd1) begin

                    ticks_left <= ROM[pos+1];
                    timer <= 0;
                    pos <= pos+2'd2;
                    state <= WAITING;

                end

                else if (c == 8'd2) begin

                    pos <= loop_start;

                end

                else if (c == 8'd3) begin

                    loop_start <= pos+1'b1;
                    pos <= pos+1'b1;

                end

                else begin

                    frame <= {1'b1,output_byte,1'b0};

                    bit_no <= 0;
                    timer <= 0;
                    pos <= pos+1'b1;

                    state <= SEND_BITS;

                end

            end

            SEND_BITS: begin

                tx_i <= frame[bit_no];

                if (timer == BIT_CLKS-1) begin

                    timer <= 0;

                    if (bit_no == 4'd9)
                        state <= FETCH;

                    else
                        bit_no <= bit_no+1'b1;

                end

                else begin

                    timer <= timer+1'b1;

                end

            end

            WAITING: begin

                tx_i <= 1'b1;

                if (ticks_left == 0) begin

                    state <= FETCH;

                end

                else if (timer == T100-1) begin

                    timer <= 0;
                    ticks_left <= ticks_left-1'b1;

                end

                else begin

                    timer <= timer+1'b1;

                end

            end

            default: begin

                state <= WAITING;
                tx_i <= 1'b1;

            end

        endcase

    end

    assign tx = tx_i;

endmodule
