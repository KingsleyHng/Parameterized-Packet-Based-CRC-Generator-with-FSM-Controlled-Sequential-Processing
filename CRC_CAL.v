module CRC_CAL #(
    parameter BITWIDTH = 8,
    parameter BITWIDTH_CRC = 8,
    parameter PACKET = 4,
    parameter[BITWIDTH_CRC-1:0] polynomial = 8'h07
    //33'h04C11DB7
)
(
    input clk,
    input rst_n,
    input [BITWIDTH*PACKET-1:0] datain,
    input start,
    output reg [BITWIDTH*PACKET-1:0] dataout,
    output reg[BITWIDTH_CRC-1:0] crc_code,
    output reg crc_done
);
    reg[1:0] state; 

    localparam IDLE = 0;
    localparam CAL = 1;
    localparam SHIFT = 2;
    localparam DONE = 3;

    reg[(BITWIDTH*PACKET)+BITWIDTH_CRC-1:0] temp_reg;
    reg[BITWIDTH*PACKET-1:0] store_reg;

    reg[$clog2(BITWIDTH*PACKET)-1:0] bit_cnt;

always@(posedge clk or negedge rst_n)begin
   if(!rst_n)begin
        temp_reg <= 'b0;
        store_reg <= 'b0;
        state <= IDLE;
        crc_done <= 0;
        dataout <= 'b0;
        crc_code <= 'b0;
        bit_cnt <= 0;
   end  
   else begin
        case(state)
            IDLE:begin
                if(start)begin
                    state <= CAL;
                    temp_reg <= {datain,{BITWIDTH_CRC{1'b0}}};
                    store_reg <= datain;
                    crc_done <= 0;
                    bit_cnt <= BITWIDTH*PACKET;
                end
                else begin
                    state <= IDLE;
                end
            end

            CAL:begin
                if(bit_cnt > 0)begin
                    if (temp_reg[(BITWIDTH*PACKET)+BITWIDTH_CRC-1]) begin
                        temp_reg[(BITWIDTH*PACKET)+BITWIDTH_CRC-1 : (BITWIDTH*PACKET)+BITWIDTH_CRC-1-BITWIDTH_CRC]<=
                        temp_reg[(BITWIDTH*PACKET)+BITWIDTH_CRC-1 : (BITWIDTH*PACKET)+BITWIDTH_CRC-1-BITWIDTH_CRC]^polynomial;
                    end
                    state <= SHIFT;
                end
                else begin
                    state <= DONE;
                end
            end


            SHIFT:begin
                temp_reg <= temp_reg << 1;
                bit_cnt <= bit_cnt - 1 ;
                state <= CAL;
            end


            DONE:begin
                dataout <= store_reg;
              crc_code <= temp_reg[(BITWIDTH*PACKET)+BITWIDTH_CRC-1 : (BITWIDTH*PACKET)];
                crc_done <= 1'b1;
                state <= IDLE;
            end

            default:begin
                dataout <= 0;
                crc_code <= 0;
                crc_done <= 0;
            end
        endcase
   end
end




endmodule