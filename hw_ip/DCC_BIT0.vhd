----------------------------------------------------------------------------------
-- Designed by Emmanuella SAKINA
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DCC_0 is
  Port (go_0 : in std_logic;
        clk_100,clk_1,reset : in std_logic;
        fin_0,sortie_dcc: out std_logic );
end DCC_0;

architecture Behavioral of DCC_0 is
    type Etat is (INIT, GEN_IMP_0 ,GEN_IMP_1,FIN_BIT0);
    signal EP,EF : Etat;

    --signaux du compteur
    signal cpt : integer range 0 to 200;
    signal cmd : std_logic_vector (1 downto 0 );

    --signaux gestion MAE 
    signal finImp0, finImp1 : std_logic;

    --signaux sortie MAE 
    signal incrCpt, razCpt : std_logic;

begin

---MACHINE A ETAT
    --Registre d'Etat
    process(reset, clk_100)
    begin
        if(reset = '0') then EP <= INIT;
        elsif (rising_edge (clk_100)) then EP <= EF;
        end if;
    end process;
    
    --Combinatoires d'Etat futurs 
    process(EP, go_0,finImp0, finImp1)
    begin
        case(EP) is
        -- Etat d'attente
        when INIT => EF <= INIT ;if (go_0 = '1') then EF <= GEN_IMP_0;end if;
        -- Génération de 0 tant que le compteur ne nous dit pas de changer
        when GEN_IMP_0 =>  EF <= GEN_IMP_0 ;if ( finImp0 = '1') then EF <= GEN_IMP_1;end if;
        -- Génération de 0 tant que le compteur ne nous dit pas d'arrêter
        when GEN_IMP_1 =>  EF <= GEN_IMP_1 ;if ( finImp1 = '1') then EF <= FIN_BIT0;end if;
        -- Réinitialisation
        when FIN_BIT0 => if (go_0 = '1') then EF <= GEN_IMP_0; else EF <= INIT ; end if;
        end case;
    end process;
    
    --combinatoires des sorties 
    process(EP)
    begin
        case(EP) is 
        when INIT => razCpt <= '1'; incrCpt <= '0' ; fin_0 <= '0'; -- On remet à 0, on ne compte pas
        when GEN_IMP_0 => razCpt <= '0'; incrCpt <= '1' ;fin_0 <= '0'; -- On compte, on ne réinitialise pas
        when GEN_IMP_1 => razCpt <= '0'; incrCpt <= '1' ;fin_0 <= '0';
        when FIN_BIT0 => razCpt <= '1'; incrCpt <= '0' ;fin_0 <= '1'; -- On arrête de compter et on a fini
        end case;
    end process;
    
    --COMPTEUR 
    
    cmd <= incrCpt&razCpt;
    process (reset , razCpt, clk_1)
    begin
        -- Reset asynchrone du timer et du reset global
        if(reset = '0' or razCpt = '1') then cpt <= 0;finImp1 <= '0';finImp0 <= '0';
        elsif (rising_edge (clk_1)) then
            case (cmd) is
            when "00" => cpt <= cpt;
            when "01" => cpt <= 0 ; 
            when "10" => cpt <= cpt+1;
            when "11" => cpt <= 0;
            when others => NULL;
            end case;

       -- Changement d'état de MAE
        if((cpt = 200)) then finImp1 <= '1'; else finImp1 <='0'; end if;
        if((cpt = 100)) then finImp0 <= '1'; else finImp0 <='0'; end if;
        end if;
    end process;
    
    sortie_dcc <= '1' when ( cpt > 100 and cpt <= 200) else '0';
        
                    

end Behavioral;
