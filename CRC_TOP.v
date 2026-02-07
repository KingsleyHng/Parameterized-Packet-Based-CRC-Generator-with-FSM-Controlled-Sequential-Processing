module CRC_TOP#(
    parameter BITWIDTH = 8,
    parameter BITWIDTH_CRC = 8,
    parameter PACKET = 4,
    parameter[BITWIDTH_CRC-1:0] polynomial = 8'h07
)(
    input clk,
    input rst_n,
    input [BITWIDTH-1:0] datain,
    input in_valid,
    input in_last,
    input crc_init,
    output[BITWIDTH*PACKET-1:0] dataout,
    output[BITWIDTH_CRC-1:0] crc_code,
    output crc_done
    );
    

    wire[BITWIDTH*PACKET-1:0] dataout_tmp;
    wire data_ready;

    CRC_SEQUENCE#(
        .BITWIDTH(BITWIDTH),
        .PACKET(PACKET))
    crc_sequence
    (   .clk(clk),
        .rst_n(rst_n),
        .datain(datain),
        .in_valid(in_valid),
        .dataout(dataout_tmp),
        .data_ready(data_ready)
    );
       
    CRC_CAL#(
     .BITWIDTH(BITWIDTH),
     .BITWIDTH_CRC(BITWIDTH_CRC),
     .PACKET(PACKET),
     .polynomial(polynomial)
    )crc_cal
    (
        .clk(clk),
        .rst_n(rst_n),
        .datain(dataout_tmp),
        .start(data_ready),
        .dataout(dataout),
        .crc_code(crc_code),
        .crc_done(crc_done)
    );

endmodule