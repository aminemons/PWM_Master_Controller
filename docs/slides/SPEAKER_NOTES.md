# Speaker notes

Presentation on Sunday 3 January 2027, 20 minutes in total. Every member must be present and present their own part: an absent member gets 0. Say it in your own words.

| Slides | Speaker | Time | Point asked by the professor |
| --- | --- | --- | --- |
| 1 to 4 | Abdelouahab | 3.5 min | Project and task split |
| 5 to 7 | Amine | 3.5 min | Own part, simulation results |
| 8 to 10 | Karim | 3.5 min | Own part, simulation results |
| 11 to 15 | Omar, with the demo | 4.5 min | Simulation results, FPGA |
| 16 to 19 | Abdelfatah | 4 min | ASIC results |
| 20 | Abdelouahab | 1 min | Conclusion |

Rehearse once together with a timer. If you are late, skip slide 12 or shorten the demo.

## Abdelouahab, slides 1 to 4
- We built a PWM controller with four independent channels and took it from the specification to a chip layout.
- Slide 3: say in one sentence what each member did. Ports and register map were fixed first, so everyone could work and test alone.
- On the architecture slide, follow one write: bus, register, channel, output.

## Amine, slides 5 to 7
- The prescaler makes one tick every S + 1 cycles. It is an enable signal, so the whole design has one clock.
- A channel is a 16-bit counter and a comparator. The output is high while the count is below DUTY.
- 0 % and 100 % are handled first: DUTY = 0 gives 0, DUTY ≥ PERIOD gives 1.
- In center mode the counter goes up and then down. The frame is twice as long, so the frequency is halved and the duty cycle stays the same.
- Show it on the figure: P = 8, D = 3. Edge mode is high for 3 of 8 ticks, center mode for 6 of 16.
- Slide 7: the test computes the expected output itself and compares it at every tick. On the capture, D goes from 6 to 7 to 8: at D = P the output stays high.
- Possible question, what limits the speed on the FPGA: the path from the PERIOD register to the counter, 8.43 ns. It computes period minus 1, compares it with the counter and chooses the next value in one cycle.
- Possible question, why `>=` and not `==` in the prescaler: if a smaller value is written while the counter is already above it, `==` would miss it and the counter would run through its full range.

## Karim, slides 8 to 10
- Every setting is a 16-bit register. After reset everything is off, and CTRL is written last to start.
- STATUS shows the real output levels, so the effect of the dead-time is visible.
- In a half bridge both transistors must never conduct together. At each change both outputs go low, the unit waits DEAD_TIME cycles, then switches the other one on.
- Slide 10: the test writes and reads every register, then checks the dead-time unit cycle by cycle.
- Possible question, what if the request changes during the wait: the delay starts again.

## Omar, slides 11 to 15
- The tests compare against computed values and stop at the first error. The same integration test passes on the synthesized netlist.
- Slide 11: point at the three PASS lines of the Vivado console. Vivado and Icarus Verilog give the same counts and stop at the same simulated time: 5,954,251 ns for the datapath, 8,211 ns for the control test, 3,601 ns for the integration test.
- Slide 13: the Vivado implementation has no failing path. 1.54 ns of the 10 ns are left.
- Possible question, why 297 flip-flops and not 262: the controller has 262 and the board wrapper adds 75, which makes 337. Vivado removes the bits that never change in the demo and keeps 297.
- All details of slide 13 are in `docs/report/FPGA_Implementation.pdf`.
- Demo order is on slide 15. Start with all switches off and press BTN0.
- If the board fails, use the photographs on slide 14.

## Abdelfatah, slides 16 to 19
- The RTL is the same as on the FPGA. Only the pads and a reset synchronizer are added.
- The logic is the small area in the middle. 52 pads set the size of the chip, not the logic.
- The first complete run failed on eight I/O paths, by up to 0.35 ns in the slow corner. The final run adds 25 buffers for setup repair, and all paths pass with 0.17 ns left.
- The critical path is a register read: address pad, read multiplexer, data pad, with no register in between. The two pads alone take 2.47 of the 5.58 ns.
- The main design rules were checked a second time in KLayout, on the released GDS file: no violation.
- Possible question, can the chip be fabricated: not yet. The 6 fF output load is only an assumption, one net exceeds the fanout limit, and the flow should be rerun from the committed files.
- Possible question, how were the 2,441 Magic errors removed: with a corrected Magic setup for this process, and by flattening three protection cells of the pads. The new bondpad, which starts at Metal 3, removed the conflicts at the pads.

## Abdelouahab, slide 20
- Close with what works, then the remaining steps.
