class fifo_driver; 
  virtual fifo_if.DRV vif; 
  mailbox #(fifo_txn) gen2drv; 
  int unsigned        n_driven; 
  function new(virtual fifo_if.DRV vif, mailbox #(fifo_txn) gen2drv); 
    this.vif   = vif; 
    this.gen2drv = gen2drv; 
  endfunction 
  task run(); 
    fifo_txn tr; 
    forever begin 
      gen2drv.get(tr);           
      @(vif.drv_cb);            
      vif.drv_cb.wr_en   <= (tr.op == WRITE); //blocksuntilthegeneratorsupplies an item 
// one transaction per clock 
      vif.drv_cb.rd_en   <= (tr.op == READ);
      vif.drv_cb.wr_data <= tr.data; 
      n_driven++; 
    end 
  endtask
endclass 