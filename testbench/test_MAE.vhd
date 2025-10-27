----------------------------------------------------------------------------------
-- Designed by Maëla DEBRIE
-- Testfile pour la MAE, vérifié graphiquement depuis Vivado
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity test_MAE is
end test_MAE;

architecture Behavioral of test_MAE is
signal reset : STD_LOGIC := '0';
signal clk_100 : STD_LOGIC := '0';
signal cmd_reg : STD_LOGIC_VECTOR (1 downto 0);
signal dcc_reg : STD_LOGIC_VECTOR (50 downto 0);
signal start_tempo : STD_LOGIC;
signal fin_tempo : STD_LOGIC;
signal go_1 : STD_LOGIC;
signal fin_1 : STD_LOGIC;
signal go_0 : STD_LOGIC;
signal fin_0 : STD_LOGIC;

begin

    E0: entity work.MAE
    port map (reset, clk_100, cmd_reg, dcc_reg, start_tempo, fin_tempo, go_1, fin_1, go_0, fin_0);

    clk_100 <= not clk_100 after 0.5ns;
    reset <= '0', '1' after 20ns;
    dcc_reg <= "000000000000000000000000000000000000000000000000000" , "111111111111110000000100110111100000000100110111101" after 10ns , "000000000000000000000000000000000000000000000000000" after 15ns, "111111111111110000000100110111100000000100110111101" after 20ns,"000000000000000000000000000000000000000000000000000" after 40ns, "011111111111110000000100110111100000000100110111101" after 41 ns; 
    fin_1 <= '0' , '1' after 30ns ,'0' after 31 ns, '1' after 40ns ,'0' after 41ns;
    fin_0 <= '0' , '1' after 58ns , '0' after 59ns, '1' after 68ns , '0' after 69ns;
    fin_tempo <= '0' , '1' after 49ns, '0' after 50ns;
        
    
end Behavioral;
