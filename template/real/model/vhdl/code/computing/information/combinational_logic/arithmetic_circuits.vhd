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

-- Implement the arithmetic circuits interface.

entity arithmetic_circuits is
  generic (
    -- Data and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 64
  );
  port (
    -- GLOBAL
    -- Clock and reset for the arithmetic circuits.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Operation selector for the arithmetic circuits.
    operation : in    std_logic_vector(1 downto 0);

    -- DATA
    -- Input operands for the arithmetic circuits.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result from the arithmetic circuits.
    data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity arithmetic_circuits;

-- Internal datapath and control for the arithmetic circuits.

architecture arithmetic_circuits_architecture of arithmetic_circuits is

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

  -- DATA_OUT = DATA_A_IN ± DATA_B_IN

  -- CONTROL
  -- Sequence the arithmetic circuits operations.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case operation is

        when "00" => -- STEP 0

          -- Control Outputs
          data_out <= std_logic_vector(signed(data_a_in) + signed(data_b_in));

        when "01" => -- STEP 1

          -- Data Outputs
          data_out <= std_logic_vector(signed(data_a_in) - signed(data_b_in));

        when "10" => -- STEP 2

          -- Data Outputs
          data_out <= std_logic_vector(signed(data_a_in) * signed(data_b_in));

        when "11" => -- STEP 3

          -- Data Outputs
          data_out <= std_logic_vector(signed(data_a_in) / signed(data_b_in));

        when others =>

          -- FSM Control
          data_out <= ZERO_DATA;

      end case;

    end if;

  end process p_control;

end architecture arithmetic_circuits_architecture;
