`include "switch_if.sv"
`include "test.sv"

// Drive the test clock and stimulus for the connected design.
module testbench;
  // Clock for the testbench.
  reg clk;

  // Toggle the clock for the simulation.
  always begin : p_clock
    #10 clk = ~clk;
  end
  // Share the switch signals with the test components.
  switch_if u_switch_if (clk);

  // Connect the switch to its local interface.
  switch u_switch (
    .clk   (clk),
    .rstn  (u_switch_if.rstn),
    .addr  (u_switch_if.addr),
    .data  (u_switch_if.data),
    .vld   (u_switch_if.vld),
    .addr_a(u_switch_if.addr_a),
    .data_a(u_switch_if.data_a),
    .addr_b(u_switch_if.addr_b),
    .data_b(u_switch_if.data_b)
  );

  // Local storage for t0.
  test t0;

  // Apply the input sequence to the test fixture.
  initial begin : p_stimulus
    {clk, u_switch_if.rstn} <= 0;

    // Apply reset and start stimulus
    #20 u_switch_if.rstn <= 1;
    t0        = new;
    t0.e0.vif = u_switch_if;
    t0.run();

    // Because multiple components and clock are running
    // in the background, we need to call $finish explicitly
    #50 $finish;
  end

  // System tasks to dump VCD waveform file
  initial begin : p_dump_waveforms
    $dumpvars;
    $dumpfile("dump.vcd");
  end
endmodule
