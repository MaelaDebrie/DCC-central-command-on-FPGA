#include "centrale_dcc.h" //Notre interface
#include "xgpio.h"  //Pour avoir accès à l'interface des GPIO
#include "xil_io.h" //Pour pouvoir utiliser le driver
#include "xparameters.h"
#include <unistd.h>

// Registre 0 : l'adresse
// Registre 1 : 1e octet de commande
// Registre 2 : 2e octet de commande
// Registre 3 : validation de la commande

/* Fonction pour écrire la commande dans les registres de manière plus lisible
 * octet1 : le 1er octet de commande
 * octet2 : le 2e octet de commande, à 0 si il n'y en a pas
 * Réalise l'écriture à travers l'interface définie par Vivado
*/
void dcc_write_cmd(int octet1, int octet2) {
	CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
			CENTRALE_DCC_S00_AXI_SLV_REG1_OFFSET, octet1);
	CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
			CENTRALE_DCC_S00_AXI_SLV_REG2_OFFSET, octet2);
}

/* Fonction pour lire la commande dans les registres de manière plus lisible
 * On utilise des pointeurs d'entier qu'on remplit
 * octet1 : le 1er octet de commande
 * octet2 : le 2e octet de commande
 * Réalise la lecture à travers l'interface définie par Vivado
*/
void dcc_read_cmd(int* octet1, int* octet2) {
	*octet1 = CENTRALE_DCC_mReadReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
			CENTRALE_DCC_S00_AXI_SLV_REG1_OFFSET);
	*octet2 = CENTRALE_DCC_mReadReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
					CENTRALE_DCC_S00_AXI_SLV_REG2_OFFSET);
}

void loop(XGpio* sw, XGpio* led, XGpio* btn) {
	//Initialisation : envoi de la 1e trame vide

	//Variables qui permettent de maintenir l'état d'une commande d'un même groupe même quand on en modifie une autre
	int cmd_0_4 = 0b10000000;
	int cmd_5_8 = 0b10110000;
	int cmd_9_12 = 0b10100000;
	int cmd_13_20 = 0;

	//Adresse actuellement sélectionnée pour le train
	int curr_addr = 0;
	XGpio_DiscreteWrite(led, 2, 0b111111); // écriture de l'adresse 0 sur les LEDs

	// Ancienne valeur des boutons-poussoirs
	int old_up = 0;
	int old_down = 0;
	int old_center = 0;

	while (1) {
		// Lecture de la commande souhaitée
		int sw_value = XGpio_DiscreteRead(sw, 1);
		// Faire une distinction de cas selon le switch de poids fort levé ; définit la commande envoyée
		if (sw_value >= 0x4000) {	    //Marche avant rapide (25) - sw14
			dcc_write_cmd(0b01101110, 0b00000000);
		} else if (sw_value >= 0x2000) {//Marche avant lente (10)- sw13
			dcc_write_cmd(0b01110110, 0b00000000);
		} else if (sw_value >= 0x1000) {//Marche arrière rapide - sw12
			dcc_write_cmd(0b01001110, 0b00000000);
		} else if (sw_value >= 0x800) {	//Marche arrière lente - sw11
			dcc_write_cmd(0b01010110, 0b00000000);
		} else if (sw_value >= 0x400) {	//Lumière on - F0 - sw10
			cmd_0_4 |= 0b00010000;
			dcc_write_cmd(cmd_0_4, 0b00000000);
		} else if (sw_value >= 0x200) {	//Lumière off - sw9
			cmd_0_4 &= 0b11101111;
			dcc_write_cmd(cmd_0_4, 0b00000000);
		} else if (sw_value >= 0x100) {	//Annonce sonore on - F13 - sw8
			cmd_13_20 |= 0b00000001;
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x80) {	//Annonce sonore off - sw7
			cmd_13_20 &= ~(0b00000001);
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x40) {	//Klaxon on - F12 - sw6
			cmd_9_12 |= 0b1000;
			dcc_write_cmd(cmd_9_12, 0b00000000);
		} else if (sw_value >= 0x20) {	//Klaxon off - sw5
			cmd_9_12 &= ~(0b1000);
			dcc_write_cmd(cmd_9_12, 0b00000000);
		} else if (sw_value >= 0x10) {	//Alerte on - F15 - sw4
			cmd_13_20 |= 0b00000100;
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x8) {	//Alerte off - sw3
			cmd_13_20 &= ~(0b00000100);
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x4) {	//Porte chauffeur ouverte - F17 - sw2
			cmd_13_20 |= 0b00010000;
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x2) {	// porte chauffeur fermée - sw1
			cmd_13_20 &= ~(0b00010000);
			dcc_write_cmd(0b11011110, cmd_13_20);
		} else if (sw_value >= 0x1) {	// Freinage d'urgence - sw0
			dcc_write_cmd(0b01100001, 0b00000000);
		} else {			// Arrêt du train
			dcc_write_cmd(0b01100000, 0b00000000);
		}

		// Lecture de la modification de l'adresse souhaitée
		// Boutons : 0 = left, 1 = center , 2 = right , 3 = up , 4 = down

		int btn_value = XGpio_DiscreteRead(btn,1);
		// Détecte l'appui sur le bouton haut
		if ((btn_value&(0b1000)) == 0b1000 && old_up == 0) curr_addr++;
		// Détecte l'appui sur le bouton bas
		if ((btn_value&(0b10000)) == 0b10000 && old_down == 0) curr_addr--;

		curr_addr = (curr_addr+7) % 7; //Valeurs de 0 à 6

		// Modification de l'affichage LED
		if (curr_addr) XGpio_DiscreteWrite(led, 2, 1<<(curr_addr-1)); //Allume la led correspondant au train qu'on commande
		else XGpio_DiscreteWrite(led, 2, 0b111111); //Pour spécifier qu'on envoie à tous les trains

		// Modification de l'adresse cible dans les slave register
		CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
						CENTRALE_DCC_S00_AXI_SLV_REG0_OFFSET, curr_addr);

		// Ecriture dans les slave registers de la valeur du enable si bouton central appuyé
		if ((btn_value&(0b10)) == 0b10 && old_center == 0)
			CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
					CENTRALE_DCC_S00_AXI_SLV_REG3_OFFSET, 1);
		else CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR,
				CENTRALE_DCC_S00_AXI_SLV_REG3_OFFSET, 0);

		// Mise à jour des variables
		old_up = (btn_value&(0b1000));
		old_down = (btn_value&(0b10000));
		old_center = (btn_value&(0b10));

		usleep(7000); // Un rebond a une durée max de 6200 microsec
	}
}

int main() {
	// Déclaration d'un XGpio pour pouvoir le lire (comme au TP2)
	XGpio sw;
	XGpio_Initialize(&sw, XPAR_LED_SW_DEVICE_ID);
	XGpio_SetDataDirection(&sw, 1, 1); //Switches est en entrée, c'est la 1e sortie

	XGpio led;
	XGpio_Initialize(&led, XPAR_LED_SW_DEVICE_ID);
	XGpio_SetDataDirection(&led, 2, 0);

	XGpio btn;
	XGpio_Initialize(&btn, XPAR_BTN_DEVICE_ID);
	XGpio_SetDataDirection(&btn, 1, 1);

	//Init the registers for the first time before the first command
	dcc_write_cmd(0b01100000, 0b00000000);

	// Permet d'envoyer une première commande non remplie de 0 
	// Commenté pour envoyer une trame de reset avec notre code
	//CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR, //Send
			//CENTRALE_DCC_S00_AXI_SLV_REG3_OFFSET, 1);
	//CENTRALE_DCC_mWriteReg(XPAR_CENTRALE_DCC_0_S00_AXI_BASEADDR, //Reset
		//CENTRALE_DCC_S00_AXI_SLV_REG3_OFFSET, 0);

	loop(&sw, &led, &btn);

 	return 0;
}

