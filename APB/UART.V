`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.12.2026 13:02:24
// Design Name: 
// Module Name: UART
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
module apb4_uart (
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

    // UART register outputs
    output logic [31:0] UART_TXDATA,
    output logic [31:0] UART_BAUD_DIV,
    output logic [31:0] UART_CONTROL
);

    logic [31:0] data_reg;
    logic [31:0] baud_div_reg;
    logic [31:0] control_reg;

    logic valid_address;

    // Register read logic
    always_comb begin

        PRDATA = 32'h00000000;
        valid_address = 1'b1;

        case (PADDR[11:0])

            // DATA register
            12'h000: PRDATA = data_reg;

            // STATUS register: bit 0 = TX ready
            12'h004: PRDATA = 32'h00000001;

            // BAUD divisor register
            12'h008: PRDATA = baud_div_reg;

            // CONTROL register
            12'h00C: PRDATA = control_reg;

            default: begin
                PRDATA = 32'h00000000;
                valid_address = 1'b0;
            end

        endcase

    end

    // APB response logic
    always_comb begin

        PREADY = PSEL;
        PSLVERR = 1'b0;

        if (PSEL && PENABLE) begin

            if (!valid_address)
                PSLVERR = 1'b1;

            // STATUS is read-only
            else if (PWRITE && PADDR[11:0] == 12'h004)
                PSLVERR = 1'b1;

        end

    end

    // Register write logic
    always_ff @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin

            data_reg     <= 32'h00000000;
            baud_div_reg <= 32'h00000001;
            control_reg  <= 32'h00000000;

        end
        else if (PSEL && PENABLE && PREADY &&
                 PWRITE && !PSLVERR) begin

            case (PADDR[11:0])

                // DATA register
                12'h000: begin

                    if (PSTRB[0])
                        data_reg[7:0] <= PWDATA[7:0];

                    if (PSTRB[1])
                        data_reg[15:8] <= PWDATA[15:8];

                    if (PSTRB[2])
                        data_reg[23:16] <= PWDATA[23:16];

                    if (PSTRB[3])
                        data_reg[31:24] <= PWDATA[31:24];

                end

                // BAUD_DIV register
                12'h008: begin

                    if (PSTRB[0])
                        baud_div_reg[7:0] <= PWDATA[7:0];

                    if (PSTRB[1])
                        baud_div_reg[15:8] <= PWDATA[15:8];

                    if (PSTRB[2])
                        baud_div_reg[23:16] <= PWDATA[23:16];

                    if (PSTRB[3])
                        baud_div_reg[31:24] <= PWDATA[31:24];

                end

                // CONTROL register
                12'h00C: begin

                    if (PSTRB[0])
                        control_reg[7:0] <= PWDATA[7:0];

                    if (PSTRB[1])
                        control_reg[15:8] <= PWDATA[15:8];

                    if (PSTRB[2])
                        control_reg[23:16] <= PWDATA[23:16];

                    if (PSTRB[3])
                        control_reg[31:24] <= PWDATA[31:24];

                end

                default: begin
                    // No write
                end

            endcase

        end

    end

    // Expose register values
    assign UART_TXDATA  = data_reg;
    assign UART_BAUD_DIV = baud_div_reg;
    assign UART_CONTROL = control_reg;

endmodule

