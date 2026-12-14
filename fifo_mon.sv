 class fifo_monitor; 
  virtual fifo_if.MON vif; 
  mailbox #(fifo_txn) mon2scb; 
  bit  rd_pending;
  bit  s_full,s_empty;
  op_e   s_op; 
  covergroup cg;
    cp_op:    coverpoint s_op; 
    cp_full:  coverpoint s_full; 
    cp_empty: coverpoint s_empty; 
  endgroup 
  function new(virtual fifo_if.MON vif, mailbox #(fifo_txn) mon2scb); 
    this.vif         = vif; 
   this.mon2scb = mon2scb; 
    cg = new(); 
  endfunction 
  task run(); 
    fifo_txn tr;
    forever begin 
      @(vif.mon_cb); 
      s_full  = vif.mon_cb.full; 
      s_empty = vif.mon_cb.empty; 
      s_op    = NOP; 
// rd_data is registered: it reflects a read accepted on the previous edge 
      if (rd_pending) begin
        tr= new();
        tr.op  = READ; 
        tr.data = vif.mon_cb.rd_data; 
        mon2scb.put(tr); 
        rd_pending = 0; 
      end 
// Only log operations the DUT actually accepted (same full/ empty it used) 
      if (vif.mon_cb.wr_en && ! vif.mon_cb.full) begin 
        tr      = new(); 
        tr.op   = WRITE; 
        tr.data = vif.mon_cb.wr_data; 
        mon2scb.put(tr); 
        s_op = WRITE; 
      end else  if (vif.mon_cb.rd_en && ! vif.mon_cb.empty) begin
        rd_pending = 1; 
        s_op = READ; 
      end 
      cg.sample(); 
    end 
  endtask 
endclass