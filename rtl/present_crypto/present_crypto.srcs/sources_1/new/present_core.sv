`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 02:05:52 PM
// Design Name: 
// Module Name: present_core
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


module present_core (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start,
    input  logic [63:0] pt,
    input  logic [79:0] key,
    output logic [63:0] ct,
    output logic        done,
    output logic        busy
);
    // ??nh ngh?a máy tr?ng thái
    typedef enum logic [1:0] {IDLE, RUN, FINAL} state_t;
    state_t st;

    logic [63:0] state;
    logic [79:0] k;
    logic [4:0]  rnd;              // ??m t? 1..31

    // --- Datapath: AddRoundKey -> SBoxLayer -> PLayer ---
    logic [63:0] ark;
    logic [63:0] sb;
    logic [63:0] pl;
    
    assign ark = state ^ k[79:16]; // AddRoundKey

    genvar j;
    generate
        for (j = 0; j < 16; j++) begin : g_sb
            present_sbox u_sb (.in(ark[4*j +: 4]), .out(sb[4*j +: 4]));
        end
    endgenerate

    present_player u_p (.in(sb), .out(pl));

    // --- Key Schedule ---
    logic [79:0] k_next;
    // Tái s? d?ng module t? h?p ?ã vi?t ? b??c tr??c
    present_keysched u_ks (
        .key_in(k),
        .round_cnt(rnd),
        .key_out(k_next)
    );

    assign busy = (st != IDLE);

    // --- FSM (Máy tr?ng thái) ---
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st    <= IDLE; 
            done  <= 1'b0; 
            ct    <= 64'd0;
            state <= 64'd0; 
            k     <= 80'd0; 
            rnd   <= 5'd0;
        end else begin
            done <= 1'b0; // M?c ??nh h? c? done
            case (st)
                IDLE: begin
                    if (start) begin
                        state <= pt; 
                        k     <= key; 
                        rnd   <= 5'd1; 
                        st    <= RUN;
                    end
                end
                
                RUN: begin
                    state <= pl;       // C?p nh?t state m?i
                    k     <= k_next;   // C?p nh?t key m?i
                    rnd   <= rnd + 5'd1;
                    
                    if (rnd == 5'd31) begin
                        st <= FINAL;   // ?? 31 vòng thì sang FINAL
                    end
                end
                
                FINAL: begin
                    ct   <= state ^ k[79:16];  // Vòng 32: K32
                    done <= 1'b1;              // B?t c? hoàn thành 1 chu k?
                    st   <= IDLE;
                end
            endcase
        end
    end
endmodule
