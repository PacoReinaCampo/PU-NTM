// Provide transactions to the sequencer for the selected test.
class peripheral_sequence extends uvm_sequence;
  // Utility declaration
  `uvm_object_utils(peripheral_sequence)

  // Constructor
  function new(
  // Name used to register the object.
               string name = "peripheral_sequence");
    super.new(name);
  endfunction

  // Configuration total number of items to be sent
  rand int num;  // Local storage for num.

  // Constraints
  constraint c1 {soft num inside {[10 : 50]};}

  // Sequence body
  virtual task body();  // Issue the transactions in this sequence.
    for (int i = 0; i < num; i++) begin
      // Sequence Item method instantiation
      peripheral_sequence_item m_item = peripheral_sequence_item::type_id::create("m_item");

      // Wait for sequencer arbitration before preparing the request.
      start_item(m_item);
      m_item.randomize();
      `uvm_info("SEQUENCE", $sformatf("Generate new item: %s", m_item.convert2str()), UVM_HIGH)
      finish_item(m_item);
    end
    `uvm_info("SEQUENCE", $sformatf("Done generation of %0d items", num), UVM_LOW)
  endtask
endclass
