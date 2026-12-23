`include "switch_item.sv"

// Generate transaction objects for the driver.
class generator;
  // Mailboxes used to exchange transactions between components.
  mailbox drv_mbx;
  event   drv_done;
  int     num       = 20;

  // Sequence item used for this transfer.
  switch_item item;

  task run();
    for (int i = 0; i < num; i++) begin
      item = new();
      item.randomize();
      $display("T=%0t [Generator] Loop:%0d/%0d create next item", $time, i + 1, num);
      drv_mbx.put(item);
      @(drv_done);
    end
    $display("T=%0t [Generator] Done generation of %0d items", $time, num);
  endtask
endclass
