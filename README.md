# PWM Master Controller

MNE303 · EDA pour circuits numériques

Contrôleur PWM à quatre canaux : période et rapport cyclique sur 16 bits, modes front et centre, sortie complémentaire avec temps mort, interface registres 16 bits.

**À lire en premier :** [passation (HANDOVER)](HANDOVER.md) · [rapport](report/PWM_Report.pdf) ([une colonne](report/PWM_Report_single_column.pdf)) · [présentation](slides/PWM_Slides.pdf)

| Dossier | Contenu |
| --- | --- |
| rtl/ | Sources Verilog du contrôleur |
| tb/ | Bancs de test auto-vérifiants |
| fpga/boolean/ | Carte Boolean, celle de la démo |
| fpga/ | Variante Arty A7-100 |
| asic/ | Flow ASIC (travail en cours dans la PR 1) |
| report/, slides/ | Rapport et présentation, sources LaTeX et PDF |
| doc/ | Guide RTL et schéma |
| validation/ | Résultats de simulation archivés |

| Partie | RTL | Banc de test |
| --- | --- | --- |
| Amine Allab — datapath PWM | rtl/amine/pwm_channel.v, rtl/amine/pwm_prescaler.v | tb/tb_amine_datapath.sv |
| Karim — logique de contrôle | rtl/karim/pwm_regif.v, rtl/karim/pwm_deadtime.v | tb/tb_karim_control.sv |
| Intégration quatre canaux | rtl/pwm_master_controller.v | tb/tb_pwm_master_controller.sv |

Le PDF dans doc/ contient la lecture du code, la carte des registres et la séquence de programmation. Le schéma fourni par l'équipe figure dans doc/schematic.pdf.

## Simulation

Sous Bash avec Icarus Verilog dans le PATH, lancer depuis la racine du dossier extrait.

    bash run_sim.sh

Le script lance en parallèle les trois bancs du contrôleur et celui de la carte Boolean, en une minute environ. Il échoue si un banc échoue. Les journaux et les traces sont écrits dans build/. Pour générer aussi pwm_amine.vcd (environ 72 Mio), lancer bash run_sim.sh +waves.

Dans Vivado, ajouter les cinq fichiers .v situés dans rtl/ et ses sous-dossiers aux Design Sources. Le top est pwm_master_controller. Ajouter les trois .sv du dossier tb/ aux Simulation Sources, puis sélectionner un banc comme top de simulation et utiliser Run All. Répéter pour les autres bancs.

## Synthèse générique

    mkdir -p build
    yosys -s synth.ys

Le test intégré tourne aussi sur build/pwm_generic_netlist.v.

## Démonstration sur la carte Boolean

    vivado -mode batch -source fpga/boolean/build.tcl

Chaque groupe de quatre interrupteurs règle un canal (rapport cyclique n/15, 1,04 kHz). LD0 à LD3 affichent les canaux et LD4 la sortie complémentaire du canal 0. BTN0 remet la démo à zéro.

Deux versions du wrapper existent. `fpga/boolean/led_only/` pilote quatre LED et correspond aux photos du rapport. `fpga/boolean/` utilise le canal 3 pour un servomoteur (50 Hz, broche M14).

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
