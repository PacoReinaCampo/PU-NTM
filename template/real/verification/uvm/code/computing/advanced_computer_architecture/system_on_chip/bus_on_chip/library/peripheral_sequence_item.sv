// Define the data fields exchanged between the sequencer and driver.
class peripheral_sequence_item extends uvm_sequence_item;
  // Utility declaration
  `uvm_object_utils(peripheral_sequence_item)

  rand bit in;  // Working values for in.
  bit      out;

  virtual function string convert2str();  // Format the transaction fields for diagnostics.
    return $sformatf("in=%0d, out=%0d", in, out);
  endfunction

  // Constructor
  function new(
  // Name used to register the object.
               string name = "peripheral_sequence_item");
    super.new(name);
  endfunction

  // Constraints
  constraint c1 {
    in dist {
      0 :/ 20,
      1 :/ 80
    };
  }
endclass
