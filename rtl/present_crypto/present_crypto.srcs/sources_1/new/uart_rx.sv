`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 07:55:30 PM
// Design Name: 
// Module Name: uart_rx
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


module uart_rx #(parameter CLKS_PER_BIT = 868) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       rx_serial,
    output logic       rx_dv,      // Xung báo ?ã nh?n xong 1 byte
    output logic [7:0] rx_byte
);
    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
    state_t st;
    
    logic [9:0] clk_count;
    logic [2:0] bit_index;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= IDLE; rx_dv <= 0; rx_byte <= 0;
            clk_count <= 0; bit_index <= 0;
        end else begin
            rx_dv <= 0; // M?c ??nh h? c?
            case (st)
                IDLE: begin
                    clk_count <= 0; bit_index <= 0;
                    if (rx_serial == 0) st <= START; // Phát hi?n bit Start (kéo xu?ng 0)
                end
                START: begin
                    if (clk_count == (CLKS_PER_BIT-1)/2) begin // ??i ??n gi?a bit start
                        if (rx_serial == 0) begin clk_count <= 0; st <= DATA; end
                        else st <= IDLE;
                    end else clk_count <= clk_count + 1;
                end
                DATA: begin
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        rx_byte[bit_index] <= rx_serial;
                        if (bit_index < 7) bit_index <= bit_index + 1;
                        else begin bit_index <= 0; st <= STOP; end
                    end
                end
                STOP: begin
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        rx_dv <= 1; // Nh?n thành công, gi??ng c?
                        clk_count <= 0; st <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule
