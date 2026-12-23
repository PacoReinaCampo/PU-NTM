// Track the input sequence and drive the state-dependent response.
module fsm (
  // Clock, reset and transfer signals for the state machine.
  input  clk,
  input  rst,
  input  in,
  output out
);

  // Reference values for idle.
  parameter IDLE = 0;
  parameter S0001 = 1;
  parameter S0010 = 2;
  parameter S0101 = 3;
  parameter S1011 = 4;

  // Working values for current state.
  reg [2:0] current_state;
  reg [2:0] next_state;

  assign out = current_state == S1011 ? 1 : 0;

  // Sequence the state machine operations.
  always @(posedge clk) begin : p_control
    if (!rst) begin
      current_state <= IDLE;
    end else begin
      current_state <= next_state;
    end
  end

  // Decode the selected operation and drive the corresponding outputs.
  always @(current_state or in) begin : p_decode
    case (current_state)
      IDLE: begin
        if (in) begin
          next_state = S0001;
        end else begin
          next_state = IDLE;
        end
      end

      S0001: begin
        if (in) begin
          next_state = IDLE;
        end else begin
          next_state = S0010;
        end
      end

      S0010: begin
        if (in) begin
          next_state = S0101;
        end else begin
          next_state = IDLE;
        end
      end

      S0101: begin
        if (in) begin
          next_state = S1011;
        end else begin
          next_state = IDLE;
        end
      end

      S1011: begin
        next_state = IDLE;
      end
    endcase
  end
endmodule
