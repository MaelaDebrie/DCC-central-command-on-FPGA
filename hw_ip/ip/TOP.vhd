----------------------------------------------------------------------------------
-- Written by Maëla DEBRIE
----------------------------------------------------------------------------------
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;

ENTITY TOP_DCC IS
        PORT (
                slv_addr : IN STD_LOGIC_VECTOR (7 DOWNTO 0); --address
                slv_oct1 : IN STD_LOGIC_VECTOR (7 DOWNTO 0); --first part of command
                slv_oct2 : IN STD_LOGIC_VECTOR (7 DOWNTO 0); --second part of command - ignored if 1-byte command
                clk_100, reset : IN STD_LOGIC; --control
                SORTIE_DCC : OUT STD_LOGIC); --output bit
END TOP_DCC;

ARCHITECTURE Behavioral OF TOP_DCC IS

        -- signal generateur trame vers registre
        SIGNAL trame_dcc : STD_LOGIC_VECTOR (50 DOWNTO 0);

        --signaux registre dcc <-> MAE 
        SIGNAL com_reg : STD_LOGIC_VECTOR (1 DOWNTO 0);
        SIGNAL sortie_reg_dcc : STD_LOGIC_VECTOR (50 DOWNTO 0);

        --signaux dcc_bit_0 <-> MAE 
        SIGNAL go_0 : STD_LOGIC;
        SIGNAL fin_0 : STD_LOGIC;

        --signaux dcc_bit_1 <-> MAE 
        SIGNAL go_1 : STD_LOGIC;
        SIGNAL fin_1 : STD_LOGIC;

        --signaux tempo <-> MAE 
        SIGNAL start_tempo : STD_LOGIC;
        SIGNAL fin_tempo : STD_LOGIC;

        --signaux dcc <-> OR
        SIGNAL dcc_1 : STD_LOGIC;
        SIGNAL dcc_0 : STD_LOGIC;

        --signaux diviseur
        SIGNAL clk_1 : STD_LOGIC;

BEGIN
        -- On crée la trame en fonction de la commande recue par le logiciel à travers les slave register
        trame_dcc <= ("11111111111111" -- Préambule
                & '0' -- separator Bit
                & slv_addr -- Champ Adresse
                & '0' -- separator Bit
                & slv_oct1 & '0' & slv_oct2 -- Champ Commande
                & '0' -- separator Bit
                & (slv_addr XOR slv_oct1 XOR slv_oct2) -- Champ Contrôle
                & '1') WHEN slv_oct1 = "11011110"

                ELSE

                ("11111111111111111111111" -- Préambule
                & '0' -- separator Bit
                & slv_addr -- Champ Adresse
                & '0' -- separator Bit
                & slv_oct1 -- Champ Commande
                & '0' -- separator Bit
                & (slv_addr XOR slv_oct1) -- Champ Contrôle
                & '1');

        -- instanciation et lien des différentes entités
        REGISTRE_DCC : ENTITY work.registre_dcc
                PORT MAP(
                        reset => reset,
                        clk_100 => clk_100,
                        com_reg => com_reg,
                        trame_dcc => trame_dcc,
                        sortie => sortie_reg_dcc);

        MAE : ENTITY work.MAE
                PORT MAP(
                        reset => reset,
                        clk_100 => clk_100,
                        cmd_reg => com_reg,
                        dcc_reg => sortie_reg_dcc,
                        start_tempo => start_tempo,
                        fin_tempo => fin_tempo,
                        go_1 => go_1,
                        fin_1 => fin_1,
                        go_0 => go_0,
                        fin_0 => fin_0);

        TEMPO : ENTITY work.COMPTEUR_TEMPO
                PORT MAP(
                        Clk => clk_100,
                        reset => reset,
                        Clk1M => clk_1,
                        Start_Tempo => Start_Tempo,
                        fin_tempo => fin_tempo);

        DCC_BIT_1 : ENTITY work.DCC_1
                PORT MAP(
                        go_1 => go_1,
                        clk_100 => clk_100,
                        clk_1 => clk_1,
                        reset => reset,
                        fin_1 => fin_1,
                        sortie_dcc => dcc_1);
        DCC_BIT_0 : ENTITY work.DCC_0
                PORT MAP(
                        go_0 => go_0,
                        clk_100 => clk_100,
                        clk_1 => clk_1,
                        reset => reset,
                        fin_0 => fin_0,
                        sortie_dcc => dcc_0);
        OR_DCC : ENTITY work.OR_DCC
                PORT MAP(
                        dcc_0 => dcc_0,
                        dcc_1 => dcc_1,
                        sortie_dcc => SORTIE_DCC);

END ARCHITECTURE