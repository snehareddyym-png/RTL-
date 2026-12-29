module apb4_subsystem (
    input  logic        PCLK,
    input  logic        PRESETn,

    // APB4 master signals
    input  logic [31:0] PADDR,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PWDATA,
    input  logic [3:0]  PSTRB,

    // APB4 response
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR,

    // GPIO signals
    input  logic [31:0] GPIO_IN,
    output logic [31:0] GPIO_OUT,
    output logic [31:0] GPIO_DIR,

    // Timer interrupt
    output logic        TIMER_IRQ,

    // UART register outputs
    output logic [31:0] UART_TXDATA,
    output logic [31:0] UART_BAUD_DIV,
    output logic [31:0] UART_CONTROL
);

    // Peripheral select signals
    logic PSEL_GPIO;
    logic PSEL_TIMER;
    logic PSEL_UART;
    logic PSEL_ERROR;

    // Individual peripheral responses
    logic [31:0] GPIO_PRDATA;
    logic [31:0] TIMER_PRDATA;
    logic [31:0] UART_PRDATA;

    logic GPIO_PREADY;
    logic TIMER_PREADY;
    logic UART_PREADY;

    logic GPIO_PSLVERR;
    logic TIMER_PSLVERR;
    logic UART_PSLVERR;

    // Address decoder
    apb4_decoder decoder (
        .PADDR      (PADDR),
        .PSEL       (PSEL),
        .PSEL_GPIO  (PSEL_GPIO),
        .PSEL_TIMER (PSEL_TIMER),
        .PSEL_UART  (PSEL_UART),
        .PSEL_ERROR (PSEL_ERROR)
    );

    // GPIO peripheral
    apb4_gpio gpio (
        .PCLK      (PCLK),
        .PRESETn   (PRESETn),
        .PADDR     (PADDR),
        .PSEL      (PSEL_GPIO),
        .PENABLE   (PENABLE),
        .PWRITE    (PWRITE),
        .PWDATA    (PWDATA),
        .PSTRB     (PSTRB),
        .PRDATA    (GPIO_PRDATA),
        .PREADY    (GPIO_PREADY),
        .PSLVERR   (GPIO_PSLVERR),
        .GPIO_IN   (GPIO_IN),
        .GPIO_OUT  (GPIO_OUT),
        .GPIO_DIR  (GPIO_DIR)
    );

    // Timer peripheral
    apb4_timer timer (
        .PCLK      (PCLK),
        .PRESETn   (PRESETn),
        .PADDR     (PADDR),
        .PSEL      (PSEL_TIMER),
        .PENABLE   (PENABLE),
        .PWRITE    (PWRITE),
        .PWDATA    (PWDATA),
        .PSTRB     (PSTRB),
        .PRDATA    (TIMER_PRDATA),
        .PREADY    (TIMER_PREADY),
        .PSLVERR   (TIMER_PSLVERR),
        .TIMER_IRQ (TIMER_IRQ)
    );

    // UART register peripheral
    apb4_uart uart (
        .PCLK         (PCLK),
        .PRESETn      (PRESETn),
        .PADDR        (PADDR),
        .PSEL         (PSEL_UART),
        .PENABLE      (PENABLE),
        .PWRITE       (PWRITE),
        .PWDATA       (PWDATA),
        .PSTRB        (PSTRB),
        .PRDATA       (UART_PRDATA),
        .PREADY       (UART_PREADY),
        .PSLVERR      (UART_PSLVERR),
        .UART_TXDATA  (UART_TXDATA),
        .UART_BAUD_DIV(UART_BAUD_DIV),
        .UART_CONTROL (UART_CONTROL)
    );

    // APB response multiplexer
    always_comb begin
        PRDATA  = 32'h00000000;
        PREADY  = 1'b0;
        PSLVERR = 1'b0;

        if (PSEL_GPIO) begin
            PRDATA  = GPIO_PRDATA;
            PREADY  = GPIO_PREADY;
            PSLVERR = GPIO_PSLVERR;
        end
        else if (PSEL_TIMER) begin
            PRDATA  = TIMER_PRDATA;
            PREADY  = TIMER_PREADY;
            PSLVERR = TIMER_PSLVERR;
        end
        else if (PSEL_UART) begin
            PRDATA  = UART_PRDATA;
            PREADY  = UART_PREADY;
            PSLVERR = UART_PSLVERR;
        end
        else if (PSEL_ERROR) begin
            // Invalid address response
            PREADY  = 1'b1;
            PSLVERR = PENABLE;
        end
    end

endmodule
