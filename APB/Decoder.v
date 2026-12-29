module apb4_decoder (

    input  logic [31:0] PADDR,
    input  logic        PSEL,

    output logic        PSEL_GPIO,
    output logic        PSEL_TIMER,
    output logic        PSEL_UART,
    output logic        PSEL_ERROR

);

always_comb begin

    // Default values
    PSEL_GPIO  = 1'b0;
    PSEL_TIMER = 1'b0;
    PSEL_UART  = 1'b0;
    PSEL_ERROR = 1'b0;

    if (PSEL) begin

        case (PADDR[15:12])

            // GPIO address range
            4'h0: PSEL_GPIO = 1'b1;

            // TIMER address range
            4'h1: PSEL_TIMER = 1'b1;

            // UART address range
            4'h2: PSEL_UART = 1'b1;

            // Invalid address
            default: PSEL_ERROR = 1'b1;

        endcase

    end

end

endmodule
