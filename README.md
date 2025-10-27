# Train control unit using DCC protocol
DEBRIE Maela & SAKINA Emmanuella
Supervised by DENOULET Julien (Associate professor at LIP6, UPMC, Sorbonne université)
Jan. - June 2025

## Compilation and running

This project was made using the Vivado (hw_ip part) - Vitis (software) environment, for the Xilinx Basys3 card.
To run it, you have to:
- Create a new Vivado project and import all files in the `hw_ip/ip` and `hw_ip` folders
- Create a bitstream and export hardware with bitstream included
- Create a new Vitis project and import the hardware platform created before
- Import the `logiciel.c` source code
- You can then launch it on your FPGA.

## Objectives

The goal of this project is to create a way to control miniature trains using the DCC protocol. To do that, we created a mixed hardware-software interface. The software part analyses the input command by the user, prepares DCC frames and transmits them to the hardware part. The hardware then creates the frame and controls the delay. Indeed, DCC doesn't directly send 0s or 1s, instead relaying on durations of 0s and 1s to transmit the information.

## References

You can read `final_report.pdf` (in French) for more information on our thought process and implementation method. This project was fairly guided so we didn't have full freedom on the implementation methods.

## Realisation

We first began by creating a full hardware implementation using a given DCC frames generator. Then we created an IP based on this hardware implementation. We then created the software part and connected it to the IP through the IP registers.

