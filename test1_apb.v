// platform/lec_apb/user/rtl/src/test1_apb.v
include "ervp_global.vh"

module TEST1_APB
(
    clk,
    rstnn,

    rpsel,
    rpenable,
    rpaddr,
    rpwrite,
    rpwdata,
    rprdata,
    rpready, 
    rpslverr
);

  parameter BW_ADDR = 1;
  parameter BW_DATA = 1;

  input wire clk, rstnn;
  input wire rpsel;
  input wire rpenable;
  input wire [BW_ADDR-1:0] rpaddr;
  input wire rpwrite;
  input wire [BW_DATA-1:0] rpwdata;
  output reg [BW_DATA-1:0] rprdata;
  output wire rpready; 
  output reg rpslverr;

  wire [8-1:0] addr_offset = rpaddr;
  reg is_valid_addr;

  reg [32-1:0] var_x, var_y, var_z;
  reg we_x, we_y, we_z;

  reg request_add;
  reg request_sub;
  reg request_mac;
  reg request_simd;
  reg [32-1:0] var_simd;
  // Relu 연산 시도...ㅎㅎ
  reg request_relu;
  reg [32-1:0] var_relu;
  reg request_leaky;
  reg [32-1:0] var_leaky;

  always@(*)
  begin
    rprdata = 0;
    is_valid_addr = 0;
    we_x = 0;
    we_y = 0;
    we_z = 0;
    request_add = 0;
    request_sub = 0;
    request_mac = 0;
    request_simd = 0;
    request_relu = 0;
    request_leaky = 0;

    if(rpsel == 1'b1)
    begin
      if(rpenable == 1'b1)
      begin
       case(addr_offset)
          8'h 0: 
          begin
            is_valid_addr = 1;
            rprdata = var_x;
            we_x = rpwrite;
          end
          8'h 4:
          begin
            is_valid_addr = 1;
            rprdata = var_y;
            we_y = rpwrite;
          end
          8'h 8: 
          begin
            is_valid_addr = 1;
            rprdata = var_z;
            we_z = rpwrite;
          end
          8'h C:
          begin
            is_valid_addr = 1;
            if(rpwrite == 1'b 1)
              request_add = 1;
            else
              request_sub = 1;
          end
          8'h 10:
          begin
            is_valid_addr = 1;
            if(rpwrite == 1'b 1)
              request_mac = 1;
          end
          8'h 14: 
          begin 
            is_valid_addr = 1;
            if(rpwrite == 1'b1) 
              request_simd = 1;
          end
          8'h 18: // ReLU
          begin 
            is_valid_addr = 1;
            if(rpwrite == 1'b1) 
              request_relu = 1;
          end
          8'h 1C: // Leaky ReLU
          begin 
            is_valid_addr = 1;
            if(rpwrite == 1'b1) 
              request_leaky = 1;
          end
          default: is_valid_addr = 0;
        endcase
      end
    end
  end

  assign rpready = 1;

  always@(posedge clk, negedge rstnn)
  begin
    if(rstnn == 0)
      var_x <= 0;
    else if(we_x == 1'b1)
      var_x <= rpwdata;
  end

  always@(posedge clk, negedge rstnn)
  begin
    if(rstnn == 0)
      var_y <= 0;
    else if(we_y == 1'b1)
      var_y <= rpwdata;
  end

   always@(posedge clk, negedge rstnn)
  begin
    if(rstnn == 0)
      var_z <= 0;
    else if(we_z == 1'b1)
      var_z <= rpwdata;
    else if(request_add)
      var_z <= var_x + var_y;
    else if(request_sub)
      var_z <= var_x - var_y;
    else if(request_mac)
      var_z <= (var_x * var_y) + rpwdata;
    else if(request_simd) 
      var_z <= var_simd;
    else if(request_relu) 
      var_z <= var_relu;
    else if(request_leaky) 
      var_z <= var_leaky;
  end

  always@(posedge clk, negedge rstnn) 
  begin
    if(rstnn == 0) 
        var_simd <= 0;
    else 
    begin // simd 더하기
        var_simd[31:24] <= var_x[31:24] + var_y[31:24];
        var_simd[23:16] <= var_x[23:16] + var_y[23:16];
        var_simd[15:8]  <= var_x[15:8]  + var_y[15:8];
        var_simd[7:0]   <= var_x[7:0]   + var_y[7:0];
    end
  end
  
  always@(posedge clk, negedge rstnn) 
  begin
    if(rstnn == 0) 
        var_relu <= 0;
    else 
    begin 
        var_relu[31:24] <= (var_x[31] == 1'b1) ? 8'h00 : var_x[31:24]; // MSB가 1 -> 음수, else 그대로
        var_relu[23:16] <= (var_x[23] == 1'b1) ? 8'h00 : var_x[23:16];
        var_relu[15:8]  <= (var_x[15] == 1'b1) ? 8'h00 : var_x[15:8]; 
        var_relu[7:0]   <= (var_x[7] == 1'b1) ? 8'h00 : var_x[7:0];
    end
  end
  
  always@(posedge clk, negedge rstnn) 
  begin
    if(rstnn == 0) 
        var_leaky <= 0;
    else 
    begin // SIMD Leaky ReLU
      var_leaky[31:24] <= (var_x[31] == 1'b1) ? $signed(var_x[31:24]) >>> 3 : var_x[31:24]; // shift 3 -> times 0.125
      var_leaky[23:16] <= (var_x[23] == 1'b1) ? $signed(var_x[23:16]) >>> 3 : var_x[23:16];
      var_leaky[15:8]  <= (var_x[15] == 1'b1) ? $signed(var_x[15:8])  >>> 3 : var_x[15:8];
      var_leaky[7:0]   <= (var_x[7]  == 1'b1) ? $signed(var_x[7:0])   >>> 3 : var_x[7:0];
    end
  end

  always@(posedge clk, negedge rstnn)
  begin
    if(rstnn == 0)
      rpslverr <= 0;
    else if(rpsel == 1'b1)
    begin
      if(rpenable == 1'b0)
        rpslverr <= 0;
      else
        rpslverr <= ~is_valid_addr;
    end
  end

endmodule