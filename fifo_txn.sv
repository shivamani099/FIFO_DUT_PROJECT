typedef enum logic [1:0] {NOP, WRITE, READ} op_e; 

class fifo_txn; 
  
  rand op_e       op; 
  rand bit [7:0] data; 
  constraint c_op { op dist {WRITE := 5, READ := 4, NOP := 1}; } 
  function string convert2string(); 
    return $sformatf("%-5s data=0x%02h", op.name(), data); 
  endfunction 
endclass 
