// Code your testbench here
// or browse Examples
`timescale 1ns/ 1ps 

`include "fifo_pkg.sv"
`include "fifo_intf.sv"
module tb_top; 
  import fifo_pkg::*; 
  logic clk = 0; 
  logic rst_n; 
  always #5 clk = ~clk; // One interface instance; the DUT and the classes see different modport views 
  fifo_if vif (.clk(clk), .rst_n(rst_n)); 
  fifo_dut dut (.vif(vif.DUT)); 
  initial begin 
    rst_n = 0; 
    repeat (2) @(posedge clk); 
    rst_n = 1; 
  end 
  initial begin 
    fifo_test t; 
    wait (rst_n); 
    // Class handles take modport- typed virtual interfaces 
    t = new(vif, vif, 200); 
    t.run(); 
    $finish; 
  end 
  // Watchdog 
  initial begin 
    #100_000; 
    $fatal(1, "Simulation timeout"); 
  end 
endmodule