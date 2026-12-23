`include "uvm_macros.svh"
import uvm_pkg::*;

`include "design_if.sv"
`include "peripheral_test.sv"

// Drive the test clock and stimulus for the connected design.
module peripheral_testbench;
  // Clock declaration
  reg clk;

  // Clock Generation
  always begin : p_clock
    #10 clk = ~clk;
  end

  // Virtual interface
  design_if u_switch_if (clk);

  // DUT instantiation
  fsm u_dut (
    .clk(clk),
    .rst(u_switch_if.rst),

    .in (u_switch_if.in),
    .out(u_switch_if.out)
  );

  // Start the configured test sequence.
  initial begin : p_run_test
    clk <= 0;

    // Passing the interface handle to lower heirarchy using set method
    uvm_config_db#(virtual design_if)::set(null, "uvm_test_top", "design_if", u_switch_if);

    // Calling TestCase
    run_test("peripheral_sample");
  end
endmodule
