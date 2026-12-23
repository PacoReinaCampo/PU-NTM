`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"

// Configure the environment and initiate stimulus.
class test;
  // Local storage for e0.
  environment e0;

  function new();
    e0 = new;
  endfunction

  // Execute the component activity for the test.
  task run();
    e0.run();
  endtask
endclass
