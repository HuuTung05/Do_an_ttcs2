`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 07:49:57 PM
// Design Name: 
// Module Name: uart_tx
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


module uart_tx #(parameter CLKS_PER_BIT = 868) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       tx_dv,      // L?nh yêu c?u phát 1 byte
    input  logic [7:0] tx_byte,
    output logic       tx_active,  // Báo b?n ?ang phát
    output logic       tx_serial,
    output logic       tx_done     // Xung báo ?ã phát xong
);
    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
    state_t st;

    logic [9:0] clk_count;
    logic [2:0] bit_index;
    logic [7:0] tx_data_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= IDLE; tx_serial <= 1; tx_active <= 0; tx_done <= 0;
            clk_count <= 0; bit_index <= 0; tx_data_r <= 0;
        end else begin
            tx_done <= 0; // M?c ??nh h? c?
            case (st)
                IDLE: begin
                    tx_serial <= 1; tx_active <= 0; clk_count <= 0; bit_index <= 0;
                    if (tx_dv) begin
                        tx_active <= 1; tx_serial <= 0; // Kéo bit Start
                        tx_data_r <= tx_byte; st <= START;
                    end
                end
                START: begin
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin clk_count <= 0; st <= DATA; end
                end
                DATA: begin
                    tx_serial <= tx_data_r[bit_index];
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        if (bit_index < 7) bit_index <= bit_index + 1;
                        else begin bit_index <= 0; st <= STOP; end
                    end
                end
                STOP: begin
                    tx_serial <= 1; // Bit Stop
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        tx_done <= 1; tx_active <= 0; st <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule