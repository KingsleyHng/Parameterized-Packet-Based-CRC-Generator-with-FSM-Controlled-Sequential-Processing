module CRC_SEQUENCE#(
    parameter BITWIDTH = 8,
    parameter PACKET = 4
)
(   input clk,
    input rst_n,
    input [BITWIDTH-1:0] datain,
    input in_valid,
    output reg [BITWIDTH*PACKET-1:0] dataout,
    output reg data_ready
);

    reg[BITWIDTH-1:0]mem[0:PACKET-1];
    integer i;
    integer k;

    reg[$clog2(PACKET):0] cnt;

    always@(posedge clk or negedge rst_n)begin
        if(!rst_n)begin
            data_ready <= 0;
            cnt <= 0;
            for(i=0; i<PACKET; i=i+1)begin
                mem[i] <= 0;
            end
        end
        else begin
            if(cnt < PACKET && in_valid)begin
                mem[cnt] <= datain;
                cnt <= cnt + 1;
                data_ready <= 0;
            end
          else if(cnt == PACKET) begin
                for(k=0; k<PACKET; k=k+1)begin
                  dataout[k*8 +: 8] <= mem[k]; 
                end
                cnt <= 0;
                data_ready <= 1;
            end
        end

    end
endmodule