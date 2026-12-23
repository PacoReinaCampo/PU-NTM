////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _               //
//                                           / _(_)    | |   | |              //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              //
//                  | |                                                       //
//                  |_|                                                       //
//                                                                            //
//                                                                            //
//              Peripheral-NTM for MPSoC                                      //
//              Neural Turing Machine for MPSoC                               //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2020-2021 by the author(s)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//
////////////////////////////////////////////////////////////////////////////////
// Author(s):
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>

// Expose the parameterized accelerator interface for the implementation template.
module accelerator_template #(
  // Data and control widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 64
) (
  // GLOBAL
  // Clock and reset for the template.
  input clk,
  input rst,

  // CONTROL
  // Request and completion handshake for the template.
  input      start,
  output reg ready,

  // DATA
  // Input operands for the template.
  input      [DATA_SIZE-1:0] data_a_in,
  input      [DATA_SIZE-1:0] data_b_in,
  input      [DATA_SIZE-1:0] data_x_in,
  output reg [DATA_SIZE-1:0] data_out
);

  //////////////////////////////////////////////////////////////////////////////
  // Control states
  //////////////////////////////////////////////////////////////////////////////

  // State encodings for the template control sequence.
  parameter [2:0] STATE_WAIT_START = 0;
  parameter [2:0] STATE_CHECK_OPERAND = 1;
  parameter [2:0] STATE_REDUCE_OPERAND = 2;
  parameter [2:0] STATE_ACCUMULATE = 3;
  parameter [2:0] STATE_CHECK_RESULT = 4;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Constant encodings for control fields.
  parameter ZERO_CONTROL = 0;
  parameter ONE_CONTROL = 1;
  parameter TWO_CONTROL = 2;
  parameter THREE_CONTROL = 3;

  // Constant encodings at the configured data width.
  parameter ZERO_DATA = 0;
  parameter ONE_DATA = 1;
  parameter TWO_DATA = 2;
  parameter THREE_DATA = 3;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  reg [2:0] template_ctrl_fsm_int;

  // Data Internal
  reg [DATA_SIZE:0] variable_u_int;
  reg [DATA_SIZE:0] variable_v_int;

  // Local storage for template internal.
  reg [DATA_SIZE:0] template_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Reduce the saved operand by DATA_X_IN before updating the accumulator.
  // The original sensitivity includes rising RST, while the reset branch samples RST low.

  // CONTROL
  // Sequence the template operations.
  always @(posedge clk or posedge rst) begin : p_control
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      // Assignation
      variable_u_int <= ZERO_DATA;
      variable_v_int <= ZERO_DATA;

      template_int <= ZERO_DATA;
    end else begin
      case (template_ctrl_fsm_int)
        STATE_WAIT_START: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Assignation
            variable_u_int <= {1'b0, data_a_in};
            variable_v_int <= {1'b0, data_b_in};

            if (data_a_in[0] == 1'b1) begin
              template_int <= {1'b0, data_b_in};
            end else begin
              template_int <= ZERO_DATA;
            end

            // FSM Control
            template_ctrl_fsm_int <= STATE_CHECK_OPERAND;
          end
        end
        STATE_CHECK_OPERAND: begin  // STEP 1
          // Assignation
          variable_u_int <= variable_u_int;
          variable_v_int <= variable_v_int;

          // FSM Control
          if (variable_v_int < {1'b0, data_x_in}) begin
            template_ctrl_fsm_int <= STATE_ACCUMULATE;
          end else begin
            template_ctrl_fsm_int <= STATE_REDUCE_OPERAND;
          end
        end
        STATE_REDUCE_OPERAND: begin  // STEP 2
          if (variable_v_int < {1'b0, data_x_in}) begin
            // FSM Control
            template_ctrl_fsm_int <= STATE_ACCUMULATE;
          end else begin
            // Assignation
            variable_v_int <= (variable_v_int - {1'b0, data_x_in});
          end
        end
        STATE_ACCUMULATE: begin  // STEP 3
          // Assignation
          if (variable_u_int[0] == 1'b1) begin
            if ((template_int + variable_v_int) < {1'b0, data_x_in}) begin
              template_int <= (template_int + variable_v_int);
            end else begin
              template_int <= (template_int + variable_v_int - {1'b0, data_x_in});
            end
          end else begin
            if (template_int >= {1'b0, data_x_in}) begin
              template_int <= (template_int - data_x_in);
            end
          end
          // FSM Control
          template_ctrl_fsm_int <= STATE_CHECK_RESULT;
        end
        STATE_CHECK_RESULT: begin  // STEP 4
          if (variable_u_int == {1'b0, ONE_CONTROL}) begin
            // Data Outputs
            data_out <= template_int[DATA_SIZE-1:0];

            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            template_ctrl_fsm_int <= STATE_WAIT_START;
          end else begin
            // FSM Control
            template_ctrl_fsm_int <= STATE_CHECK_OPERAND;
          end
        end
        default: begin
          // FSM Control
          template_ctrl_fsm_int <= STATE_WAIT_START;
        end
      endcase
    end
  end

endmodule
