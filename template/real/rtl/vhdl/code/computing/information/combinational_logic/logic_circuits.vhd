--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2023-2024 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.computing_pkg.all;

-- Register the selected bitwise operation on each rising edge. Active-low reset clears the result.

entity logic_circuits is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 64
  );
  port (
    -- GLOBAL
    -- Clock and reset for the logic circuits.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Operation selector for the logic circuits.
    operation : in    std_logic_vector(3 downto 0);

    -- DATA
    -- Input operands for the logic circuits.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result from the logic circuits.
    data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity logic_circuits;

-- Internal datapath and control for the logic circuits.

architecture logic_circuits_architecture of logic_circuits is

------------------------------------------------------------------------------
-- Types
------------------------------------------------------------------------------

------------------------------------------------------------------------------
-- Constants
------------------------------------------------------------------------------

------------------------------------------------------------------------------
-- Signals
------------------------------------------------------------------------------

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = function(DATA_A_IN, DATA_B_IN)

  -- CONTROL
  -- Sequence the logic circuits operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case operation is

        when "0000" => -- STEP 0

          -- Control Outputs
          data_out <= ZERO_DATA;

        when "0001" => -- STEP 1

          -- Data Outputs
          data_out <= data_a_in and data_b_in;

        when "0010" => -- STEP 2

          -- Data Outputs
          data_out <= data_a_in and not data_b_in;

        when "0011" => -- STEP 3

          -- Data Outputs
          data_out <= data_a_in;

        when "0100" => -- STEP 4

          -- Data Outputs
          data_out <= not data_a_in and data_b_in;

        when "0101" => -- STEP 5

          -- Data Outputs
          data_out <= data_b_in;

        when "0110" => -- STEP 6

          -- Data Outputs
          data_out <= data_a_in xor data_b_in;

        when "0111" => -- STEP 7

          -- Data Outputs
          data_out <= data_a_in or data_b_in;

        when "1000" => -- STEP 8

          -- Data Outputs
          data_out <= data_a_in nor data_b_in;

        when "1001" => -- STEP 9

          -- Data Outputs
          data_out <= data_a_in xnor data_b_in;

        when "1010" => -- STEP 10

          -- Data Outputs
          data_out <= not data_b_in;

        when "1011" => -- STEP 11

          -- Data Outputs
          data_out <= not data_b_in or data_a_in;

        when "1100" => -- STEP 12

          -- Data Outputs
          data_out <= not data_a_in;

        when "1101" => -- STEP 13

          -- Data Outputs
          data_out <= not data_a_in or data_b_in;

        when "1110" => -- STEP 14

          -- Data Outputs
          data_out <= data_a_in nand data_b_in;

        when "1111" => -- STEP 15

          -- Data Outputs
          data_out <= FULL_DATA;

        when others =>

          -- FSM Control
          data_out <= ZERO_DATA;

      end case;

    end if;

  end process p_control;

end architecture logic_circuits_architecture;
