`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 02:41:55 PM
// Design Name: 
// Module Name: tb_present_core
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


module tb_present_core;
    logic clk = 0;
    logic rst_n = 0;
    logic start = 0;
    logic [63:0] pt;
    logic [79:0] key;
    logic [63:0] ct;
    logic done, busy;
    
    int errors = 0;
    int i;

    // Bo nho RAM mo phong de chua 1000 vector tu Python
    logic [63:0] mem_pt  [0:999];
    logic [79:0] mem_key [0:999];
    logic [63:0] mem_ct  [0:999];

    // Ket noi voi present_core
    present_core dut (.*); // Cu phap SV tu dong noi day theo ten bien

    always #5 clk = ~clk;  // Tao xung nhip 100MHz

    // Task tu dong day 1 vector vao va kiem tra
    task automatic run_vec(input logic [63:0] p, input logic [79:0] k, input logic [63:0] exp);
        @(negedge clk); 
        pt = p; 
        key = k; 
        start = 1;
        
        @(negedge clk); 
        start = 0;
        
        wait (done); 
        @(negedge clk);
        
        if (ct !== exp) begin
            $display("FAIL: pt=%016h key=%020h got=%016h exp=%016h", p, k, ct, exp);
            errors++;
        end
    endtask

    initial begin
        // 1. Doc du lieu tu 3 file cua Python sinh ra vao RAM mo phong
        $readmemh("pt.mem", mem_pt);
        $readmemh("key.mem", mem_key);
        $readmemh("ct.mem", mem_ct);

        // 2. Reset he thong
        #20 rst_n = 1;
        
        // 3. Kiem tra 4 vector chuan tu bai bao goc
        $display("=== BAT DAU KIEM TRA 4 VECTOR CHUAN ===");
        run_vec(64'h0, 80'h0, 64'h5579C1387B228445);
        run_vec(64'h0, {80{1'b1}}, 64'hE72C46C0F5945049);
        run_vec({64{1'b1}}, 80'h0, 64'hA112FFC72F68417B);
        run_vec({64{1'b1}}, {80{1'b1}}, 64'h3333DCD3213210D2);

        // 4. Ban lien tuc 1000 vector ngau nhien
        $display("=== BAT DAU KIEM TRA 1000 VECTOR TU PYTHON ===");
        for (i = 0; i < 1000; i++) begin
            run_vec(mem_pt[i], mem_key[i], mem_ct[i]);
        end

        // 5. Tong ket Log (In ra lam bao cao)
        $display("=======================================");
        $display(" DONE: %0d error(s)", errors); 
        $display("=======================================");
        $finish;
    end
endmodule