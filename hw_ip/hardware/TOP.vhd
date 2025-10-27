----------------------------------------------------------------------------------
-- Created by Emmanuella SAKINA
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TOP_DCC is
 Port (  sw	: in STD_LOGIC_VECTOR(7 downto 0);
        clk_100,reset : in STD_LOGIC;
        SORTIE_DCC : out STD_LOGIC);
end TOP_DCC;

architecture Behavioral of TOP_DCC is

-- signal generateur trame vers registre
signal trame_dcc : STD_LOGIC_VECTOR (50 downto 0);

--signaux registre dcc <-> MAE 
signal com_reg : STD_LOGIC_VECTOR (1 downto 0);
signal sortie_reg_dcc : STD_LOGIC_VECTOR (50 downto 0);

--signaux dcc_bit_0 <-> MAE 
signal go_0 : STD_LOGIC;
signal fin_0 : STD_LOGIC;

--signaux dcc_bit_1 <-> MAE 
signal go_1 : STD_LOGIC;
signal fin_1 : STD_LOGIC;

--signaux tempo <-> MAE 
signal start_tempo : STD_LOGIC;
signal fin_tempo : STD_LOGIC;

--signaux dcc <-> OR
signal dcc_1 : STD_LOGIC;
signal dcc_0 : STD_LOGIC;

--signaux diviseur
signal clk_1 : STD_LOGIC;

begin
    -- Création et lien entre les différentes entités 
    GENERATEUR_TRAME : entity work.DCC_FRAME_GENERATOR 
                        port map(Interrupteur => sw,
                                Trame_DCC => trame_dcc);
    
    REGISTRE_DCC : entity work.registre_dcc
                port map(reset => reset,
                        clk_100 => clk_100,
                        com_reg => com_reg,
                        trame_dcc => trame_dcc,
                        sortie => sortie_reg_dcc);
                
    MAE : entity work.MAE
                port map(reset => reset,
                        clk_100 => clk_100,
                        cmd_reg => com_reg,
                        dcc_reg => sortie_reg_dcc,
                        start_tempo => start_tempo,
                        fin_tempo => fin_tempo,
                        go_1 => go_1,
                        fin_1 => fin_1,
                        go_0 => go_0,
                        fin_0 => fin_0);
                
    TEMPO : entity work.COMPTEUR_TEMPO
                port map(Clk => clk_100,
                          reset => reset,
                          Clk1M => clk_1,
                          Start_Tempo => Start_Tempo,
                          fin_tempo => fin_tempo);
    
    DCC_BIT_1: entity work.DCC_1
                port map(go_1 => go_1,
                        clk_100 => clk_100,
                        clk_1 => clk_1,
                        reset => reset,
                        fin_1 => fin_1,
                        sortie_dcc => dcc_1 );
                        
                
    DCC_BIT_0: entity work.DCC_0
               port map(go_0 => go_0,
                        clk_100 => clk_100,
                        clk_1 => clk_1,
                        reset => reset,
                        fin_0 => fin_0,
                        sortie_dcc => dcc_0 );
                        
    
    OR_DCC : entity work.OR_DCC
                port map(dcc_0 =>  dcc_0,
                        dcc_1 => dcc_1,
                        sortie_dcc => SORTIE_DCC);
                
    DIVISEUR_HORLOGE: entity work.CLK_DIV
                port map(Reset => reset,
                        Clk_In => clk_100,
                        Clk_Out => clk_1);
                
end Behavioral;
