// Bundle the switch request and both output channels for verification.
interface switch_if (
  // Clock for the switch if.
  input bit clk
);
  // Working values for rstn.
  logic rstn;
  logic vld;

  // Address and associated transfer fields.
  logic [ 7:0] addr;
  logic [15:0] data;

  // Working values for address a.
  logic [ 7:0] addr_a;
  logic [15:0] data_a;

  // Working values for address b.
  logic [ 7:0] addr_b;
  logic [15:0] data_b;
endinterface
