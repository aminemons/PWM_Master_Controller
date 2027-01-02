# Speaker notes

Presentation on Sunday 3 January 2027, 20 minutes in total. Every member must be present and present their own part: an absent member gets 0. Say it in your own words.

| Slides | Speaker | Time | Point asked by the professor |
| --- | --- | --- | --- |
| 1 to 6 | Abdelouahab | 3.5 min | Project and task split |
| 7 to 10 | Amine | 3.5 min | Own part, simulation results |
| 11 to 14 | Karim | 3.5 min | Own part, simulation results |
| 15 to 21 | Omar, with the demo | 5 min | Simulation results, FPGA |
| 22 to 25 | Abdelfatah | 3.5 min | ASIC results |
| 26 | Abdelouahab | 1 min | Conclusion |

Rehearse once together with a timer. If you are late, skip slides 3 and 16. The illustrated slides need only one or two sentences each.

## Abdelouahab, slides 1 to 6
- Slide 2: PWM is a fast on/off signal. The longer it stays on in each period, the more average power.
- Slide 4: the same RTL files are simulated, put on the board and made into a chip layout.
- We built a PWM controller with four independent channels and took it from the specification to a chip layout.
- Slide 5: say in one sentence what each member did, and the management role of each one. Ports and register map were fixed first, so everyone could work and test alone.
- Slide 6, architecture: follow one write: bus, register, channel, output.

## Amine, slides 7 to 10
- The prescaler makes one tick every S + 1 cycles. It is an enable signal, so the whole design has one clock.
- Slide 8: a channel is a 16-bit counter and a comparator. The output is high while the count is below DUTY.
- 0 % and 100 % are handled first: DUTY = 0 gives 0, DUTY ≥ PERIOD gives 1.
- Slide 9: asymmetric means edge-aligned, one edge moves. Symmetric means center-aligned, both edges move around the middle. The top drawing shows the principle with equal periods.
- In center mode the counter goes up and then down. The frame is twice as long, so the frequency is halved and the duty cycle stays the same.
- Show it on the bottom figure: P = 8, D = 3. Edge mode is high for 3 of 8 ticks, center mode for 6 of 16.
- Slide 10: the test computes the expected output itself and compares it at every tick. On the capture, D goes from 6 to 7 to 8: at D = P the output stays high.
- Possible question, what limits the speed on the FPGA: the path from the PERIOD register to the counter, 8.43 ns. It computes period minus 1, compares it with the counter and chooses the next value in one cycle.
- Possible question, why `>=` and not `==` in the prescaler: if a smaller value is written while the counter is already above it, `==` would miss it and the counter would run through its full range.

## Karim, slides 11 to 14
- Every setting is a 16-bit register. After reset everything is off, and CTRL is written last to start.
- STATUS shows the real output levels, so the effect of the dead-time is visible.
- Slide 12: in a half bridge both transistors must never conduct together. At each change both outputs go low, the unit waits DEAD_TIME cycles, then switches the other one on.
- Slide 14: the test writes and reads every register, then checks the dead-time unit cycle by cycle.
- Possible question, what if the request changes during the wait: the delay starts again.

## Omar, slides 15 to 21
- The tests compare against computed values and stop at the first error. The same integration test passes on the synthesized netlist.
- Slide 15: point at the three PASS lines of the Vivado console. Vivado and Icarus Verilog give the same counts and stop at the same simulated time: 5,954,251 ns for the datapath, 8,211 ns for the control test, 3,601 ns for the integration test.
- Slide 17: in a real product a processor writes the registers. On the board, the sequencer does it.
- Slide 18: the Vivado implementation has no failing path. 1.54 ns of the 10 ns are left.
- Possible question, why 297 flip-flops and not 262: the controller has 262 and the board wrapper adds 75, which makes 337. Vivado removes the bits that never change in the demo and keeps 297.
- Slide 19: the Hardware Manager shows the board connected and programmed. "End of startup status: HIGH" means that the FPGA has started.
- Possible question, what does "no supported soft debug core" mean: we did not add a logic analyzer inside the FPGA. It is not an error.
- All details of slides 17 to 20 are in `docs/report/FPGA_Implementation.pdf`.
- Demo order is on slide 21. Start with all switches off and press BTN0.
- If the board fails, use the photographs on slide 20.

## Abdelfatah, slides 22 to 25
- The RTL is the same as on the FPGA. Only the pads and a reset synchronizer are added.
- The logic is the small area in the middle. 52 pads set the size of the chip, not the logic.
- The first complete run failed on eight I/O paths, by up to 0.35 ns in the slow corner. The final run adds 25 buffers for setup repair, and all paths pass with 0.17 ns left.
- The critical path is a register read: address pad, read multiplexer, data pad, with no register in between. The two pads alone take 2.47 of the 5.58 ns.
- The main design rules were checked a second time in KLayout, on the released GDS file: no violation.
- Possible question, can the chip be fabricated: not yet. The 6 fF output load is only an assumption, one net exceeds the fanout limit, and the flow should be rerun from the committed files.
- Possible question, how were the 2,441 Magic errors removed: with a corrected Magic setup for this process, and by flattening three protection cells of the pads. The new bondpad, which starts at Metal 3, removed the conflicts at the pads.

## Abdelouahab, slide 26
- The slide repeats the three results: simulation, FPGA, ASIC. Say one sentence for each.
- Then the two ideas for a next version, and thank the professor.
- Possible question, did you measure the frequency on the board: no. The values come from simulation, and the LEDs show which outputs are active.
