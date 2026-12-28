`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 10:17:23 AM
// Design Name: 
// Module Name: present_keysched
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


module present_keysched (
    input  logic [79:0] key_in,
    input  logic [4:0]  round_cnt,
    output logic [79:0] key_out
);
    logic [79:0] k_rot;
    logic [3:0]  sbox_out;

    // 1. D?ch vòng trái 61 bit (t??ng ???ng n?i ?uôi 19 bit chéo lên ??u)
    assign k_rot = {key_in[18:0], key_in[79:19]};

    // 2. Tra b?ng S-Box cho 4 bit cao nh?t
    present_sbox sbox_inst (
        .in (k_rot[79:76]),
        .out(sbox_out)
    );

    // 3. Ráp k?t qu? và XOR b? ??m vòng
    always_comb begin
        key_out = k_rot;
        key_out[79:76] = sbox_out;
        key_out[19:15] = k_rot[19:15] ^ round_cnt;
    end
endmodule
