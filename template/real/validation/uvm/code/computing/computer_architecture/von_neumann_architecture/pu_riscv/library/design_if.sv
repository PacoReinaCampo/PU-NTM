// Share the clock, reset and data signals between the DUT and verification components.
interface design_if (
  // Clock for the design interface.
  input bit clk
);

  // Declaration of signals
  logic rst;
  logic in;
  logic out;

  // Sample and drive the interface relative to the rising clock edge.
  clocking cb @(posedge clk);
    default input #1step output #3ns;
    input out;
    output in;
  endclocking
endinterface
