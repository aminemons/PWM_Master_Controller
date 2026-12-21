# PWM Master Controller

MNE303 · EDA pour circuits numériques

| Partie | RTL | Banc de test |
| --- | --- | --- |
| Amine Allab — datapath PWM | rtl/amine/pwm_channel.v, rtl/amine/pwm_prescaler.v | tb/tb_amine_datapath.sv |
| Karim — logique de contrôle | rtl/karim/pwm_regif.v, rtl/karim/pwm_deadtime.v | tb/tb_karim_control.sv |
| Intégration quatre canaux | rtl/pwm_master_controller.v | tb/tb_pwm_master_controller.sv |

Le PDF dans doc/ contient la lecture du code, la carte des registres et la séquence de programmation. Le schéma fourni par l'équipe figure dans doc/schematic.pdf. La carte des registres reprend la convention du premier paquet RTL. Elle est à confirmer avec l'équipe avant de figer l'interface.

## Simulation

Sous Bash avec Icarus Verilog dans le PATH, lancer depuis la racine du dossier extrait.

    bash run_sim.sh

Les trois bancs s'arrêtent au premier échec. Les traces Karim et intégration sont écrites dans build/. Pour générer aussi pwm_amine.vcd (environ 72 Mio), lancer bash run_sim.sh +waves.

Dans Vivado, ajouter les cinq fichiers .v situés dans rtl/ et ses sous-dossiers aux Design Sources. Le top est pwm_master_controller. Ajouter les trois .sv du dossier tb/ aux Simulation Sources, puis sélectionner un banc comme top de simulation et utiliser Run All. Répéter pour les autres bancs.

## Synthèse générique

    mkdir -p build
    yosys -s synth.ys

Le test intégré tourne aussi sur build/pwm_generic_netlist.v.

## Démonstration FPGA

Carte de référence : Digilent Arty A7-100 Rev. D/E. Depuis la racine, lancer `vivado -mode batch -source fpga/build.tcl`. Le bouton BTN0 remet la démo à zéro. À son relâchement, le wrapper configure les quatre sorties PWM à 1 kHz, avec des rapports cycliques nominaux de 25 %, 50 %, 75 % et 90 %. La voie 0 applique un temps mort de 20 cycles à 100 MHz (200 ns). Les LED affichent les quatre voies. Les broches JA1–JA4 exposent les voies 0–3 et JA7 expose la sortie complémentaire de la voie 0. Adapter le XDC avant de cibler une autre carte.

## ASIC full-chip implementation

The selected target is **IHP SG13G2**. The implementation scope includes the
standard-cell core, 44 functional signal pads, core and I/O power/ground pads,
bondpads, pad ring, core PDN, ESD-aware I/O integration review, physical
verification, and GDSII export.

- [ASIC status and overview](asic/README.md)
- [IHP SG13G2 implementation workspace](asic/ihp_sg13g2/README.md)
- [Proposed 44-signal pinout](asic/ihp_sg13g2/padframe/pinout.csv)

The full-chip setup is a preparation baseline and has not yet been executed.
The 10 ns clock target, output drive strength, supply-pad counts, and die/core
geometry remain provisional until requirements and PDK checks are completed.

## Existing project documentation

- [ASIC flow tracking](asic/README.md)
- [Part I — System specification and architecture](report/part-1.md)
