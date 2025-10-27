----------------------------------------------------------------------------------
-- Designed by Emmanuella SAKINA
-- Utilisé pour tester DCC 0 et DCC 1 - il suffit de changer l'entité
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity test_dcc_bits is
end test_dcc_bits;

architecture Behavioral of test_dcc_bits is
signal go_0,reset,fin_0,sortie_dcc : std_logic;
signal clk_100 : std_logic := '0';
signal clk_1 : std_logic := '0';
begin
-- Déclaration de l'entité
    dcc_0 : entity work.DCC_0
            port map (go_0, clk_100,clk_1,reset,fin_0,sortie_dcc);
    
    -- Déclaration de l'horloge
    clk_100 <= not clk_100 after 5ns;
    clk_1 <= not clk_1 after 500ns;
    
    reset <= '0', '1' after 700ns;
    go_0 <= '0' , '1' after 800ns , '0' after 810ns , '1' after 300000ns , '0' after 300010ns;
    
end Behavioral;
