----------------------------------------------------------------------------------
-- Designed by Maëla DEBRIE
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity MAE is
    Port ( reset : in STD_LOGIC;
           clk_100 : in STD_LOGIC;
           cmd_reg : out STD_LOGIC_VECTOR (1 downto 0); -- Commande vers le registre DCC
           dcc_reg : in STD_LOGIC_VECTOR (50 downto 0); -- Registre DCC
           start_tempo : out STD_LOGIC;                 -- Début de temporisation
           fin_tempo : in STD_LOGIC;
           go_1 : out STD_LOGIC;                        -- Début de génération de 1
           fin_1 : in STD_LOGIC;                        -- Fin de génération de 1
           go_0 : out STD_LOGIC;
           fin_0 : in STD_LOGIC);
end MAE;

architecture Behavioral of MAE is
-- Liste des états possibles
type etat is (INIT, INIT_TEMPO, START_1, START_0, WAIT_FIN, GO_TEMPO, WAIT_TEMPO);
signal EP, EF: etat;

-- Constantes pour clarifier le code
constant LOAD : STD_LOGIC_VECTOR(1 downto 0) := "10";
constant SHIFT: STD_LOGIC_VECTOR(1 downto 0) := "01";
begin

-- Gestion EP / EF
process (reset, clk_100)
begin
    -- Reset asynchrone bas
    if reset = '0' then EP <= INIT;
    elsif rising_edge(clk_100) then EP <= EF;
    end if;
end process;

-- Calcul de l'état futur
process (EP, dcc_reg, fin_tempo, fin_1, fin_0)
begin
    case EP is
    when INIT => EF <= INIT_TEMPO;
    -- On décide du signal à envoyer
    when INIT_TEMPO => if dcc_reg(50)='1' then EF <= START_1 ; 
                elsif dcc_reg(50)='0' then EF <= START_0 ;
                else EF <= INIT_TEMPO; -- Si ni 1 ni 0 - type std_logic
                end if;
    when START_1 => EF <= WAIT_FIN;
    when START_0 => EF <= WAIT_FIN;
    when WAIT_FIN => 
        -- Génération du bit suivant
        if (fin_0='1' or fin_1='1') and dcc_reg /= 0 and dcc_reg(50) = '1' then EF <= START_1;
        elsif (fin_0='1' or fin_1='1') and dcc_reg /= 0 and dcc_reg(50) = '0' then EF <= START_0;
        -- Si le registre entier vaut 0, c'est qu'on a fini (puisque bit de fin est 1)
        elsif (fin_0='1' or fin_1='1') and dcc_reg = 0 then EF <= GO_TEMPO;
        else EF <= WAIT_FIN;
        end if;
    when GO_TEMPO => if dcc_reg = 0 then EF <= GO_TEMPO; else EF <= WAIT_TEMPO; end if; -- Attente de la synchro avec registre DCC
    when WAIT_TEMPO => if fin_tempo ='1' and dcc_reg(50)='1' then EF <= START_1;
                       elsif fin_tempo ='1' and dcc_reg(50)='0' then EF <= START_0;
                       else EF <= WAIT_TEMPO;
                       end if;
    end case;
end process;

-- Calcul des sorties
process (EP)
begin
    case EP is
        -- On veut un nouveau registre DCC
    when INIT       => cmd_reg     <= LOAD;
                       start_tempo <= '0';
                       go_1        <= '0';
                       go_0        <= '0';
    when INIT_TEMPO => cmd_reg     <= LOAD;
                       start_tempo <= '0';
                       go_1        <= '0';
                       go_0        <= '0';
    -- On shifte le registre DCC pendant qu'on envoie le 1 pour limiter les délais
    when START_1    => cmd_reg     <= SHIFT;
                       start_tempo <= '0';
                       go_1        <= '1';
                       go_0        <= '0';
    when START_0    => cmd_reg     <= SHIFT;
                       start_tempo <= '0';
                       go_1        <= '0';
                       go_0        <= '1';
    -- Attente sans rien faire de la fin de l'envoi
    when WAIT_FIN   => cmd_reg     <= "00";
                       start_tempo <= '0';
                       go_1        <= '0';
                       go_0        <= '0';
    -- On charge un nouveau registre DCC
    when GO_TEMPO   => cmd_reg     <= LOAD;
                       start_tempo <= '1';
                       go_1        <= '0';
                       go_0        <= '0';
    when WAIT_TEMPO => cmd_reg     <= "00";
                       start_tempo <= '0';
                       go_1        <= '0';
                       go_0        <= '0';
    end case;
end process;
end Behavioral;
