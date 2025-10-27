----------------------------------------------------------------------------------
-- Company: SORBONNE UNIVERSITE
-- Designed by: J.DENOULET, Winter 2021
-- Complété par Maëla DEBRIE
-- Module Name: DCC_FRAME_GENERATOR - Behavioral
-- Project Name: Centrale DCC
-- Target Devices: NEXYS 4 DDR
-- 
--	Générateur de Trames de Test pour la Centrale DCC
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DCC_FRAME_GENERATOR is
    Port ( Interrupteur	: in STD_LOGIC_VECTOR(7 downto 0);	    -- Interrupteurs de la Carte
           Trame_DCC 	: out STD_LOGIC_VECTOR(50 downto 0));	-- Trame DCC de Test					
end DCC_FRAME_GENERATOR;

architecture Behavioral of DCC_FRAME_GENERATOR is
-- Addr entre 0 et 6 (1-6 : train ; 0 : broadcast)
signal addr: std_logic_vector(7 downto 0) := x"01";

begin
-- Génération d'une Trame selon l'Interrupteur Tiré vers le Haut
-- Si Plusieurs Interupteurs Sont Tirés, Celui de Gauche Est Prioritaire

process(Interrupteur)
begin
	
	-- Interrupteur 7 Activé
		--> Trame Marche Avant du Train d'Adresse i
	if Interrupteur(7)='1' then
	-- On fixe la vitesse à step12
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "01110111"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "01110111")	-- Champ Contréle
					& '1'	;			    -- Stop Bit

	-- Interrupteur 6 Activé
		--> Trame Marche Arriére du Train d'Adresse i
	elsif Interrupteur(6)='1' then
	-- On fixe la vitesse à step12
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "01010111"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "01010111")	-- Champ Contréle
					& '1'	;			    -- Stop Bit


	-- Interrupteur 5 Activé
		--> Allumage des Phares du Train d'Adresse i
	elsif Interrupteur(5)='1' then
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "10010000"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "10010000")	-- Champ Contréle
					& '1'	;			    -- Stop Bit

	-- Interrupteur 4 Activé
		--> Extinction des Phares du Train d'Adresse i
	elsif Interrupteur(4)='1' then
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "10000000"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "10000000")	-- Champ Contréle
					& '1'	;	

	-- Interrupteur 3 Activé
		--> Activation du Klaxon (Fonction F11) du Train d'Adresse i
	elsif Interrupteur(3)='1' then
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "10100100"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "10100100")	-- Champ Contréle
					& '1'	;	

	-- Interrupteur 2 Activé
		--> Réamorcage du Klaxon (Fonction F11) du Train d'Adresse i
	elsif Interrupteur(2)='1' then
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "10100000"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "10100000")	-- Champ Contréle
					& '1'	;	

	-- Interrupteur 1 Activé
		--> Annonce SNCF (Fonction F13) du Train d'Adresse i
	elsif Interrupteur(1)='1' then
		Trame_DCC <=  "11111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "1101111000000001"    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "11011110" xor "00000001")	-- Champ Contréle
					& '1'	;	
					
	-- Interrupteur 0 Activé
		--> Annonce SNCF (Fonction F13) du Train d'Adresse i
	elsif Interrupteur(0)='1' then
		Trame_DCC <=  "11111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "1101111000000000"    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "11011110" xor "00000000")	-- Champ Contréle
					& '1'	;	

	-- Aucun Interrupteur Activé
		--> Arrét du Train d'Adresse i
	else 
		Trame_DCC <=  "11111111111111111111111"		-- Préambule
					& '0'				    -- Start Bit
					& addr				    -- Champ Adresse
					& '0'				    -- Start Bit
					& "01100000"		    -- Champ Commande
					& '0'				    -- Start Bit
					& (addr xor "01100000")	-- Champ Contréle
					& '1'	;	
	end if;
end process;
end Behavioral;

