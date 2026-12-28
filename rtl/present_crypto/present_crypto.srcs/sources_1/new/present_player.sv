`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 10:15:40 AM
// Design Name: 
// Module Name: present_player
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


module present_player (
    input  logic [63:0] in,
    output logic [63:0] out
);
    genvar i;
    generate
        for (i = 0; i < 63; i++) begin : p_layer_routing
            assign out[(16 * i) % 63] = in[i];
        end
    endgenerate
    assign out[63] = in[63];
endmodule
