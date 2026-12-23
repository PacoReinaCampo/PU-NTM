// Route valid input data according to the programmable address boundary.
module switch #(
  // Number of address bits exposed on the interface.
  parameter ADDR_WIDTH = 8,
  parameter DATA_WIDTH = 16,
  parameter ADDR_DIV   = 8'h3F
) (
  // Clock and reset for the switch.
  input clk,
  input rstn,
  input vld,

  // Address and associated transfer fields.
  input [ADDR_WIDTH-1:0] addr,
  input [DATA_WIDTH-1:0] data,

  // Interface values for address a.
  output reg [ADDR_WIDTH-1:0] addr_a,
  output reg [DATA_WIDTH-1:0] data_a,

  // Interface values for address b.
  output reg [ADDR_WIDTH-1:0] addr_b,
  output reg [DATA_WIDTH-1:0] data_b
);

  // Sequence the switch operations.
  always @(posedge clk) begin : p_control
    if (!rstn) begin
      addr_a <= 0;
      data_a <= 0;
      addr_b <= 0;
      data_b <= 0;
    end else begin
      if (vld) begin
        if (addr >= 0 & addr <= ADDR_DIV) begin
          addr_a <= addr;
          data_a <= data;
          addr_b <= 0;
          data_b <= 0;
        end else begin
          addr_a <= 0;
          data_a <= 0;
          addr_b <= addr;
          data_b <= data;
        end
      end
    end
  end
endmodule
