// Define the sample verification component.
class peripheral_sample extends peripheral_test;
  // Utility declaration
  `uvm_component_utils(peripheral_sample)

  // Constructor
  function new(input string name = "peripheral_sample",  // Instance name in the verification hierarchy.
               input uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build phase
  virtual function void build_phase(  // Set up component resources during the UVM build phase.
    // UVM phase associated with this callback.
    uvm_phase phase);
    pattern = 4'b1011;
    super.build_phase(phase);
    seq.randomize() with {num inside {[300 : 500]};};
  endfunction
endclass
