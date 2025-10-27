----------------------------------------------------------------------------------
-- Designed by Emmanuella SAKINA
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity OR_DCC is
     Port ( dcc_0 , dcc_1 : in std_logic ;
           sortie_dcc :  out std_logic     );
end OR_DCC;

architecture Data of OR_DCC is

begin

      sortie_dcc <= dcc_0 or dcc_1;

end Data;
