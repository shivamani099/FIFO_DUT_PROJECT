interface fifo_if (input logic clk, input logic rst_n); 
logic       wr_en; 
logic [7:0] wr_data; 
logic       rd_en; 
logic [7:0] rd_data; 
logic       full; 
logic       empty; 
// Driver view: drive inputs (with output skew), sample status (with input skew) 
clocking drv_cb @(posedge clk); 
  default input #1step output #1; 
  output wr_en, wr_data, rd_en; 
  input  full, empty; 
endclocking 
// Monitor view: sample everything, drive nothing 
clocking mon_cb @(posedge clk); 
  default input #1step; 
  input wr_en, wr_data, rd_en, rd_data, full, empty; 
endclocking
  // Each modport exposes only what that component is allowed to touch 
modport DRV (clocking drv_cb, input clk, rst_n); 
modport MON (clocking mon_cb, input clk, rst_n); 
modport DUT (input  clk, rst_n, wr_en, wr_data, rd_en, 
             output rd_data, full, empty); 
endinterface