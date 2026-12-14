class fifo_scoreboard; 
  mailbox #(fifo_txn) mon2scb; 
  bit [7:0]  exp_q[$];        
  int unsigned  n_pass, n_fail; 
  function new(mailbox #(fifo_txn) mon2scb); 
    this.mon2scb = mon2scb; 
  endfunction
  
  task run(); 
    fifo_txn   tr; 
    bit [7:0]  expd; 
    forever begin mon2scb.get(tr); 
      if (tr.op == WRITE) begin 
        exp_q.push_back(tr.data); 
      end else if (tr.op == READ) begin 
        if (exp_q.size() == 0) begin 
          n_fail++; 
          $error("READ from model- empty FIFO, DUT returned 0x%02h", tr.data);
        end else begin 
          expd = exp_q.pop_front(); 
          if (expd === tr.data) n_pass++; 
          else begin 
            n_fail++; 
            $error("Mismatch: expected 0x%02h, got 0x%02h", expd, tr.data);
          end 
        end 
      end 
    end 
  endtask 
  function void report(); 
    $display("SCOREBOARD: pass=%0d fail=%0d leftover_in_model=%0d", 
             n_pass, n_fail, exp_q.size()); 
  endfunction 
endclass 