`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 07:57:48 PM
// Design Name: 
// Module Name: present_uart_ctrl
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


module present_uart_ctrl (
    input  logic clk,
    input  logic rst_n,
    input  logic rx_serial,   // Dây c?m ra ngoài PC (RX)
    output logic tx_serial    // Dây c?m ra ngoài PC (TX)
);
    // Tín hi?u n?i b? UART
    logic       rx_dv;
    logic [7:0] rx_byte;
    logic       tx_dv;
    logic [7:0] tx_byte;
    logic       tx_active, tx_done;

    // G?i module UART
    uart_rx u_rx (.clk(clk), .rst_n(rst_n), .rx_serial(rx_serial), .rx_dv(rx_dv), .rx_byte(rx_byte));
    uart_tx u_tx (.clk(clk), .rst_n(rst_n), .tx_dv(tx_dv), .tx_byte(tx_byte), .tx_active(tx_active), .tx_serial(tx_serial), .tx_done(tx_done));

    // Tín hi?u n?i b? Present Core
    logic start_cipher, cipher_done, cipher_busy;
    logic [63:0] pt_reg;
    logic [79:0] key_reg;
    logic [63:0] ct_reg;

    // G?i lõi mã hóa PRESENT-80 
    present_core u_cipher (
        .clk(clk), .rst_n(rst_n), .start(start_cipher),
        .pt(pt_reg), .key(key_reg), .ct(ct_reg), 
        .done(cipher_done), .busy(cipher_busy)
    );

    // Máy tr?ng thái ?i?u khi?n
    typedef enum logic [2:0] {IDLE, RX_GATHER, WAIT_CIPHER, TX_SEND, TX_WAIT} state_t;
    state_t st;
    
    logic [4:0] byte_cnt; // ??m byte (nh?n 18, phát 8)

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= IDLE; start_cipher <= 0; tx_dv <= 0; tx_byte <= 0;
            byte_cnt <= 0; pt_reg <= 0; key_reg <= 0;
        end else begin
            start_cipher <= 0; tx_dv <= 0;
            
            case (st)
                IDLE: begin
                    byte_cnt <= 0;
                    if (rx_dv) begin
                        // ??t byte ??u tiên vào ?áy ?? chu?n b? d?ch d?n lên ??nh
                        pt_reg <= {56'h00, rx_byte}; 
                        
                        byte_cnt <= 1;
                        st <= RX_GATHER;
                    end
                end
                
                RX_GATHER: begin
                if (rx_dv) begin
                    byte_cnt <= byte_cnt + 1;
                    
                    if (byte_cnt < 8) begin
                        // Ti?p t?c d?ch Plaintext (Byte 1 ??n 7)
                        pt_reg <= {pt_reg[55:0], rx_byte};
                    end else if (byte_cnt == 8) begin
                        // ??T BYTE ??U TIÊN C?A KEY VÀO ?ÁY THANH GHI
                        key_reg <= {72'h0, rx_byte};
                    end else if (byte_cnt < 18) begin
                        // D?ch các byte ti?p theo c?a Key (Byte 9 ??n 17)
                        key_reg <= {key_reg[71:0], rx_byte};
                    end
                    
                    if (byte_cnt == 17) begin
                        start_cipher <= 1;
                        st <= WAIT_CIPHER;
                    end
                end
            end
                
                WAIT_CIPHER: begin
                    if (cipher_done) begin
                        byte_cnt <= 0;
                        st <= TX_SEND;
                    end
                end
                
                TX_SEND: begin
                tx_dv <= 1; // Bóp cò truy?n ?úng 1 nh?p clock
                tx_byte <= ct_reg[63 - (8 * byte_cnt) -: 8]; 
                st <= TX_WAIT; // L?p t?c nh?y sang tr?ng thái ch?
            end
            
            TX_WAIT: begin
                if (tx_done) begin
                    byte_cnt <= byte_cnt + 1;
                    if (byte_cnt == 7) begin
                        st <= IDLE; // Phát xong byte th? 8 (t? 0 ??n 7) thì v? ng?
                    end else begin
                        st <= TX_SEND; // Ch?a xong thì quay l?i phát byte ti?p theo
                    end
                end
            end
            endcase
        end
    end
endmodule
