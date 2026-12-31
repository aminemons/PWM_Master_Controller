# Speaker notes

15 minutes in total, then 10 minutes of questions. Say it in your own words; each member is questioned on their own part.

| Slides | Speaker | Time |
| --- | --- | --- |
| 1 to 4 | Abdelouahab | 3 min |
| 5 and 6 | Amine | 2.5 min |
| 7 and 8 | Karim | 2.5 min |
| 9 to 12 | Omar, with the live demo | 4 min |
| 13 and 14 | Abdelfatah | 2 min |
| 15 | Abdelouahab | 1 min |

## Abdelouahab, slides 1 to 4
- We built a PWM controller with four independent channels and took it from the specification to a chip layout.
- The work was split into datapath, control and integration. Ports and register map were fixed first, so everyone could test alone.
- On the architecture slide, follow one write: bus, register, channel, output.

## Amine, slides 5 and 6
- The prescaler makes one tick every S + 1 cycles. It is an enable signal, so the whole design has one clock.
- A channel is a 16-bit counter and a comparator. The output is high while the count is below DUTY.
- 0 % and 100 % are handled first: DUTY = 0 gives 0, DUTY ≥ PERIOD gives 1.
- In center mode the counter goes up and then down. The frame is twice as long, so the frequency is halved and the duty cycle stays the same.
- Show it on the figure: P = 8, D = 3. Edge mode is high for 3 of 8 ticks, center mode for 6 of 16.
- Possible question, why `>=` and not `==` in the prescaler: if a smaller value is written while the counter is already above it, `==` would miss it and the counter would run through its full range.

## Karim, slides 7 and 8
- Every setting is a 16-bit register. After reset everything is off, and CTRL is written last to start.
- STATUS shows the real output levels, so the effect of the dead-time is visible.
- In a half bridge both transistors must never conduct together. At each change both outputs go low, the unit waits DEAD_TIME cycles, then switches the other one on.
- Possible question, what if the request changes during the wait: the delay starts again.

## Omar, slides 9 to 12
- The tests compare against computed values and stop at the first error. The same integration test passes on the synthesized netlist.
- Vivado and Icarus Verilog stop at the same simulated time: 8,211 ns for the control test, 3,601 ns for the integration test.
- Demo order is on slide 12. Start with all switches off and press BTN0.
- If the board fails, use the photographs on slide 11.

## Abdelfatah, slides 13 and 14
- The logic is the small area in the middle. 52 pads set the size of the chip, not the logic.
- The first complete run failed on eight I/O paths, by up to 0.35 ns in the slow corner. The final run adds 25 buffers for setup repair, and all paths pass with 0.17 ns left.
- The critical path is a register read: address pad, read multiplexer, data pad, with no register in between. The two pads alone take 2.47 of the 5.58 ns.
- Possible question, can the chip be fabricated: not yet. The 6 fF output load is only an assumption, one net exceeds the fanout limit, and the flow should be rerun from the committed files.
- Possible question, how were the 2,441 Magic errors removed: with a corrected Magic setup for this process, and by flattening three protection cells of the pads. The new bondpad, which starts at Metal 3, removed the conflicts at the pads.

## Abdelouahab, slide 15
- Close with what works, then the remaining steps. Update this slide if the measurements are done by then.
