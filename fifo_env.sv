class fifo_env; 
  mailbox #(fifo_txn) gen2drv = new(); 
  mailbox #(fifo_txn) mon2scb = new(); 
  fifo_generator  gen; 
  fifo_driver     drv; 
  fifo_monitor    mon; 
  fifo_scoreboard scb; 
  
  function new(virtual fifo_if.DRV drv_vif, 
               virtual fifo_if.MON mon_vif, 
               int unsigned n_txns); 
    
    gen = new(gen2drv, n_txns); 
    drv = new(drv_vif, gen2drv); 
    mon = new(mon_vif, mon2scb); 
    scb = new(mon2scb); 
  endfunction 
  task run(); 
    fork 
      gen.run(); 
      drv.run(); 
      mon.run(); 
      scb.run(); 
    join_none 
    
    wait (gen.done.triggered); 
    while (gen2drv.num() != 0)
      @(mon.vif.mon_cb);
    repeat (5) @(mon.vif.mon_cb);                    
// flush the pipeline 
    scb.report(); 
    $display("Functional coverage: %0.2f%%",
             mon.cg.get_inst_coverage()); 
  endtask 
endclass
 