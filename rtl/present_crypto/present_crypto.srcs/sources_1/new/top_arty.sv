`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 10:23:53 PM
// Design Name: 
// Module Name: top_arty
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


module top_arty (
    input  wire clk,       // Xung nh?p 100MHz t? th?ch anh trên board
    input  wire rx_serial, // Tín hi?u RX nh?n t? cáp USB
    output wire tx_serial  // Tín hi?u TX g?i ra cáp USB
);

    wire rst_n_vio;

    // 1. Nhúng VIO ?? t?o Reset ?o ?i?u khi?n trên máy tính
    vio_0 u_vio (
        .clk(clk),
        .probe_out0(rst_n_vio)
    );

    // 2. Nhúng Module Chính (h? th?ng PRESENT + UART)
    present_uart_ctrl u_present_ctrl (
        .clk(clk),
        .rst_n(rst_n_vio),
        .rx_serial(rx_serial),
        .tx_serial(tx_serial)
    );

    // 3. Nhúng ILA ?? soi sóng v?t lý trên chip th?t
    ila_0 u_ila (
        .clk(clk),
        .probe0(rx_serial),
        .probe1(tx_serial),
        .probe2(rst_n_vio) 
    );

endmodule
