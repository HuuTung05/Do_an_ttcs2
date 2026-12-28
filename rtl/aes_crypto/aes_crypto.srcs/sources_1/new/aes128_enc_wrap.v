`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/01/2026 10:17:00 AM
// Design Name: 
// Module Name: aes128_enc_wrap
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


// Wrapper ?o AES-128 (secworks/aes) ? ch? ?? CH? MÃ HÓA, ?? so sánh công b?ng v?i PRESENT.
//  - encdec n?i c?ng = 1 (encipher)  -> công c? t?ng h?p lo?i b? nhánh gi?i mã
//  - keylen n?i c?ng = 0 (128 bit)   -> khóa 128 bit n?m ? key[255:128] c?a aes_core
// Giao di?n tách 2 pha nh? lõi g?c:
//   init=1 (1 xung): m? r?ng khóa (ch? c?n khi ??I khóa)
//   next=1 (1 xung): mã hóa 1 block (46 chu k? theo README c?a secworks)
module aes128_enc_wrap (
    input              clk,
    input              reset_n,
    input              init,
    input              next,
    input      [127:0] key,
    input      [127:0] block,
    output             ready,
    output     [127:0] result,
    output             result_valid
);
    aes_core core (
        .clk(clk), .reset_n(reset_n),
        .encdec(1'b1),
        .init(init), .next(next), .ready(ready),
        .key({key, 128'h0}),
        .keylen(1'b0),
        .block(block), .result(result), .result_valid(result_valid)
    );
endmodule
