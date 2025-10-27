----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.03.2025 10:45:52
-- Design Name: 
-- Module Name: Test_Top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Test_Top is
--  Port ( );
end Test_Top;

architecture Behavioral of Test_Top is
signal switches: std_logic_vector (7 downto 0) := x"00";
signal output: std_logic;
signal clk: std_logic :='0';
signal raz: std_logic := '0';
begin
    top_0: entity work.Top_dcc
        port map (switches, clk, raz, output);
-- 7 : marche avant
-- 6 : marche arrière
-- 5 : allumer les phares
-- 4 : éteindre les phares
-- 3 : allumer klaxon
-- 2 : éteindre (réarmer) klaxon
-- 1 : annonce SNCF 
-- 0 : réarmer annonce SNCF
-- Aucun : arrêt du train   
    clk <= not clk after 0.5 ns;
    raz <= '1' after 1 ns;
    process
    begin
    end process;
end Behavioral;
