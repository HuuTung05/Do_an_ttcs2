`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 08:23:20 PM
// Design Name: 
// Module Name: tb_system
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


module tb_system;
    logic clk = 0;
    logic rst_n = 0;
    logic rx_serial = 1; // M?c ??nh ???ng truy?n UART ? m?c cao (Idle)
    logic tx_serial;

    // G?i module ?i?u khi?n trung tâm
    present_uart_ctrl dut (
        .clk(clk), .rst_n(rst_n),
        .rx_serial(rx_serial), .tx_serial(tx_serial)
    );

    // T?o clock 100MHz (Chu k? 10ns)
    always #5 clk = ~clk;

    // Tham s? baudrate: 100MHz / 115200 = 868 clk/bit
    localparam BAUD_TIME = 868 * 10; 

    // Task gi? l?p PC g?i 1 byte xu?ng FPGA
    task send_byte(input [7:0] b);
        integer i;
        begin
            rx_serial = 0; #(BAUD_TIME); // Start bit
            for (i = 0; i < 8; i++) begin
                rx_serial = b[i]; #(BAUD_TIME); // Data bits
            end
            rx_serial = 1; #(BAUD_TIME); // Stop bit
        end
    endtask

    initial begin
        // 1. Reset h? th?ng
        #100 rst_n = 1;
        #1000;

        // 2. G?i 8 byte Plaintext (Ví d?: 00 00 00 00 00 00 00 00)
        $display("--- GUI PLAINTEXT ---");
        repeat(8) send_byte(8'h00);

        // 3. G?i 10 byte Key (Ví d?: 00 00 00 00 00 00 00 00 00 00)
        $display("--- GUI KEY ---");
        repeat(10) send_byte(8'h00);

        // 4. Ch? h? th?ng FPGA mã hóa và g?i tr? CT qua tx_serial
        $display("--- CHO FPGA PHAN HOI ---");
        # (3000 * 10); // Ch? m?t kho?ng th?i gian ?? dài
        
        $display("--- KET THUC MO PHONG ---");
        $finish;
    end
endmodule
