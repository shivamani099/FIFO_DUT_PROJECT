// Code your design here
`timescale 1ns/ 1ps 

module fifo_dut (fifo_if.DUT vif); 
  
localparam int DEPTH = 4; 
  
logic [7:0] mem [DEPTH]; 
logic [2:0] wptr, rptr; // extra MSB distinguishes full from empty            

  wire  [2:0] count = wptr - rptr; 
  
assign vif.full  = (count == 3'd4); 
assign vif.empty = (count == 3'd0); 
 
  // Illegal operations are silently ignored, as in many real FIFOs 
wire do_wr = vif.wr_en && ! vif.full; 
wire do_rd = vif.rd_en && ! vif.empty; 
  
always_ff @(posedge vif.clk or negedge vif.rst_n) begin 
if (! vif.rst_n) begin 
  wptr        <= '0; 
  rptr        <= '0; 
  vif.rd_data <= '0; 
end else begin 
  if (do_wr) begin 
    mem[wptr[1:0]] <= vif.wr_data; 
    wptr           <= wptr + 1'b1; 
  end 
  if (do_rd) begin 
    vif.rd_data <= mem[rptr[1:0]];   // registered read: data appears next cycle 
    rptr          <= rptr + 1'b1; 
  end 
end 
end 
endmodule

 