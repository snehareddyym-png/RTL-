module apb4_timer (
    input  logic        PCLK,
    input  logic        PRESETn,

    // APB4 signals
    input  logic [31:0] PADDR,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PWDATA,
    input  logic [3:0]  PSTRB,

    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR,

    // Timer interrupt
    output logic        TIMER_IRQ
);

    logic [31:0] control_reg;
    logic [31:0] counter_reg;
    logic [31:0] compare_reg;
    logic [31:0] status_reg;

    logic valid_address;

    // APB read address decoding
    always_comb begin

        PRDATA = 32'h00000000;
        valid_address = 1'b1;

        case (PADDR[11:0])

            12'h000: PRDATA = control_reg;
            12'h004: PRDATA = counter_reg;
            12'h008: PRDATA = compare_reg;
            12'h00C: PRDATA = status_reg;

            default: begin
                PRDATA = 32'h00000000;
                valid_address = 1'b0;
            end

        endcase
    end

    // APB response
    always_comb begin

        PREADY = PSEL;
        PSLVERR = 1'b0;

        if (PSEL && PENABLE && !valid_address)
            PSLVERR = 1'b1;

    end

    // Timer register and counter operation
    always_ff @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin

            control_reg <= 32'h00000000;
            counter_reg <= 32'h00000000;
            compare_reg <= 32'h00000000;
            status_reg  <= 32'h00000000;

        end
        else begin

            // APB register writes
            if (PSEL && PENABLE && PREADY && PWRITE &&
                !PSLVERR) begin

                case (PADDR[11:0])

                    // CONTROL register
                    12'h000: begin

                        if (PSTRB[0])
                            control_reg[7:0] <= PWDATA[7:0];

                        if (PSTRB[1])
                            control_reg[15:8] <= PWDATA[15:8];

                        if (PSTRB[2])
                            control_reg[23:16] <= PWDATA[23:16];

                        if (PSTRB[3])
                            control_reg[31:24] <= PWDATA[31:24];

                    end

                    // COUNTER register
                    12'h004: begin

                        if (PSTRB[0])
                            counter_reg[7:0] <= PWDATA[7:0];

                        if (PSTRB[1])
                            counter_reg[15:8] <= PWDATA[15:8];

                        if (PSTRB[2])
                            counter_reg[23:16] <= PWDATA[23:16];

                        if (PSTRB[3])
                            counter_reg[31:24] <= PWDATA[31:24];

                    end

                    // COMPARE register
                    12'h008: begin

                        if (PSTRB[0])
                            compare_reg[7:0] <= PWDATA[7:0];

                        if (PSTRB[1])
                            compare_reg[15:8] <= PWDATA[15:8];

                        if (PSTRB[2])
                            compare_reg[23:16] <= PWDATA[23:16];

                        if (PSTRB[3])
                            compare_reg[31:24] <= PWDATA[31:24];

                    end

                    // STATUS: write 1 to clear interrupt
                    12'h00C: begin

                        if (PSTRB[0] && PWDATA[0])
                            status_reg[0] <= 1'b0;

                    end

                    default: begin
                        // No write
                    end

                endcase

            end

            // Counter operation
            // Counter stops at compare value.
            // A match sets the interrupt status.
            if (control_reg[0] && !status_reg[0]) begin

                if (counter_reg == compare_reg) begin

                    status_reg[0] <= 1'b1;

                end
                else begin

                    counter_reg <= counter_reg + 1'b1;

                end

            end

        end

    end

    // Interrupt output
    assign TIMER_IRQ = status_reg[0];

endmodule
