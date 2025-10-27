----------------------------------------------------------------------------------
-- Designed by DEBRIE Maela
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity registre_dcc is
-- Codage de la commande MAE :
--      00 / 11 : aucune action
--      01 : shift
--      10 : charger une nouvelle trame
    Port ( reset : in STD_LOGIC;                          -- Reset bus AXI
           clk_100 : in STD_LOGIC;                        -- Horloge 100MHz
           com_reg : in STD_LOGIC_VECTOR (1 downto 0);    -- Commande transmise par la MAE
           trame_dcc : in STD_LOGIC_VECTOR (50 downto 0); -- Valeur transmise par le générateur de trame
           sortie : out STD_LOGIC_VECTOR (50 downto 0));
end registre_dcc;

architecture Behavioral of registre_dcc is
signal trame : std_logic_vector(50 downto 0);
begin
    process (reset, clk_100)
    begin
        if reset = '0' then -- reset bas
            trame <= (others => '0');
        elsif rising_edge(clk_100) then
            case com_reg is
            when "01"   => trame <= trame (49 downto 0) & '0'; -- Shift avec 0
            when "10"   => trame <= trame_dcc;                 -- Changement de trame
            when others => trame <= trame;
            end case;
        end if;
    end process;

sortie <= trame; --On transmet la trame entière
-- La MAE détecte qu'on a fini de transmettre la trame quand registre_dcc envoie 0000
-- En effet, le dernier bit d'une trame est 1 ; si on n'envoie que des 0, c'est qu'on l'a déjà shifté
end Behavioral;
