----------------------------------------------------------------------------------
-- Designed by Maëla DEBRIE
-- Testbench du composant registre_dcc
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity test_registre_dcc is
end test_registre_dcc;

architecture Behavioral of test_registre_dcc is
signal reset : STD_LOGIC :='0';
signal clk_100 : STD_LOGIC :='0';
signal com_reg : STD_LOGIC_VECTOR (1 downto 0) := "00";
signal trame_dcc : STD_LOGIC_VECTOR (50 downto 0);
signal sortie : STD_LOGIC_VECTOR (50 downto 0);

begin
    E0: entity work.registre_dcc
    port map (reset, clk_100, com_reg, trame_dcc, sortie);

    -- Comportement de base
    reset <= '0' ,'1' after 10 ns;
    clk_100 <= not clk_100 after 0.5 ns;
    
    process
    begin
        -- Init
        wait for 3 ns;
        trame_dcc <= "000011110000111100001111000011110000111100001111001";
        
        -- First load
        wait for 13 ns;
        com_reg <= "10";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "000011110000111100001111000011110000111100001111001" report "Trame incorrecte après load" severity error;
        
        -- 1e Shift
        wait for 3 ns;
        com_reg <= "01";
        wait for 1 ns;
        com_reg <= "00";
        -- Input trame changes as well but should not affect sortie
        trame_dcc <= "010101010101010101010101010101010101010101010100000";
        assert sortie = "000111100001111000011110000111100001111000011110010" report "Trame incorrecte après 1e shift" severity error;
        
        -- 2e Shift - works if command set before rising edge
        wait for 1 ns;
        com_reg <= "01";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "001111000011110000111100001111000011110000111100100" report "Trame incorrecte après 2e shift"  severity error;

        -- 3e Shift
        wait for 1 ns;
        com_reg <= "01";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "011110000111100001111000011110000111100001111001000" report "Trame incorrecte après 3e shift"  severity error;

        -- 2e Load - should return value of new trame_dcc register
        wait for 2 ns;
        com_reg <= "10";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "010101010101010101010101010101010101010101010100000" report "Trame incorrecte après 2e load";
        
        -- 4e Shift
        wait for 1 ns;
        com_reg <= "01";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "101010101010101010101010101010101010101010101000000" report "Trame incorrecte après 4e shift";

        -- 3e Load - should re-load same register because it didn't change
        wait for 2 ns;
        com_reg <= "10";
        wait for 1 ns;
        com_reg <= "00";
        assert sortie = "010101010101010101010101010101010101010101010100000" report "Trame incorrecte après 3e load";
        
        wait;
    end process;
end Behavioral;