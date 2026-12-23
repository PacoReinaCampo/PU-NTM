// Bundle switch input fields and the observed output channels.
class switch_item;
  rand bit [ 7:0] addr;  // Address and associated transfer fields.
  rand bit [15:0] data;  // Local storage for data.

  // Working values for address a.
  bit [ 7:0] addr_a;
  bit [15:0] data_a;
  bit [ 7:0] addr_b;
  bit [15:0] data_b;

  // This function allows us to print contents of the data
  // packet so that it is easier to track in a logfile
  function void print(
  // Diagnostic tag identifying the source.
                      string tag = "");
    $display("T=%0t %s addr=0x%0h data=0x%0h addr_a=0x%0h data_a=0x%0h addr_b=0x%0h data_b=0x%0h", $time, tag, addr,
             data, addr_a, data_a, addr_b, data_b);
  endfunction
endclass
