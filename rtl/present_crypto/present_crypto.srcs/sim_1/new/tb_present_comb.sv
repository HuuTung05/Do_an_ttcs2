`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 10:22:14 AM
// Design Name: 
// Module Name: tb_present_comb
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


module tb_present_comb();

    // Bi?n cho S-box
    logic [3:0]  sbox_in;
    logic [3:0]  sbox_out;
    
    // Bi?n cho P-layer
    logic [63:0] p_in;
    logic [63:0] p_out;
    
    // Bi?n cho Key Schedule
    logic [79:0] key_in;
    logic [4:0]  round_cnt;
    logic [79:0] key_out;

    // G?n k?t (Instantiate) các kh?i ph?n c?ng
    present_sbox u_sbox (
        .in(sbox_in), 
        .out(sbox_out)
    );

    present_player u_player (
        .in(p_in), 
        .out(p_out)
    );

    present_keysched u_keysched (
        .key_in(key_in), 
        .round_cnt(round_cnt), 
        .key_out(key_out)
    );

    // K?ch b?n mô ph?ng
    initial begin
       
        // --- Ki?m tra S-Box ---
        $display("\n[1] TEST S-BOX");
        sbox_in = 4'h0; #10; $display("In: %x -> Out: %x (Mong doi: c)", sbox_in, sbox_out);
        sbox_in = 4'hF; #10; $display("In: %x -> Out: %x (Mong doi: 2)", sbox_in, sbox_out);

        // --- Ki?m tra P-Layer ---
        $display("\n[2] TEST P-LAYER (Hoan vi bit)");
        p_in = 64'h0000_0000_0000_0001; #10; // Bit 0 là 1
        $display("In: %016x -> Out: %016x (Bit 0 giu nguyen)", p_in, p_out);
        
        p_in = 64'h0000_0000_0000_0002; #10; // Bit 1 là 1
        $display("In: %016x -> Out: %016x (Bit 1 bay sang bit 16)", p_in, p_out);

        // --- Ki?m tra Key Schedule ---
        $display("\n[3] TEST KEY SCHEDULE");
        key_in = 80'h0000_0000_0000_0000_0000; 
        round_cnt = 5'd1; 
        #10;
        $display("Round  : %0d", round_cnt);
        $display("Key in : %020x", key_in);
        $display("Key out: %020x", key_out);
        $display("K.vong : %016x (64 bit cao cua Key out)", key_out[79:16]);

        $finish;
    end
endmodule
