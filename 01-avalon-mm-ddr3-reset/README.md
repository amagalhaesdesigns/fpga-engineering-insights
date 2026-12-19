# Episode 01 — Avalon-MM burst reset

**Status: initial educational implementation; simulation and hardware validation pending.**

Two instances of a four-beat, 32-bit Avalon-MM write host are compared:

- **Normal:** both hosts complete a burst while the agent applies backpressure.
- **Unsafe:** a synchronous operational reset intentionally interrupts the second burst while beat 3 is stalled. The scoreboard should report only two accepted beats.
- **Controlled:** a reset request is latched; the remaining beats complete before the reset-applied pulse. The scoreboard should report all four accepted beats.

The behavioral scoreboard is not a DDR3 model. An incomplete burst does not prove that a physical DDR3 controller will lock up. Actual behavior depends on the IP, interface and reset topology.

## Windows 11 / ModelSim

Install a compatible version of Quartus Prime Standard and ModelSim/Questa separately. Existing version and licensing should be verified locally. This example uses VHDL-2008. No hardware IP is needed for this simulation.

From the ModelSim Transcript, change into the simulation directory:

```tcl
cd {C:/Projetos/git/fpga-engineering-insights/01-avalon-mm-ddr3-reset/simulation}
do run_simulation.do
```

Expected (not yet verified) messages:
- PASS: normal burst with backpressure
- PASS: safe reset drained the burst; unsafe reset left two beats outstanding

The testbench stops automatically or fails on assertion/timeout. Inspect `safe_write`, `unsafe_write`, `stall`, `op_reset`, `safe_applied`, `unsafe_applied`, and the accepted-beat counters.

## Assumptions and limits

- Single clock, synchronous coordinated system reset, synchronous one-cycle operational reset request.
- Four words per burst; fixed byte address zero and full byte-enable; `constantBurstBehavior=true`, `waitrequestAllowance=0`.
- One write burst outstanding, no explicit write responses and no read interface yet.
- Operational reset is an acknowledgment pulse in this example, not a generated global reset. If the downstream agent never accepts the pending beats, graceful reset cannot complete; timeout/escalation is a future design topic.
- The unsafe generic is for educational simulation only. Do not use it with real memory.
- The agent scoreboard tracks accepted beats and checks the known sequence, not physical memory contents.

## Roadmap

- [ ] Run ModelSim and capture waveforms on the personal Windows workstation.
- [ ] Add a behavioral read agent, outstanding read accounting and a data readback test.
- [ ] Produce the narrated Portuguese simulation episode and English subtitles.
- [ ] Implement the safe version using the Arrow SoCKit FPGA-side DDR3 and Platform Designer; verify the board revision, IP configuration, clocks and calibration.
- [ ] Validate real memory access and capture SignalTap traces.
- [ ] Produce the hardware episode.

Reference: [Avalon Interface Specifications, section 3.5.5](https://cdrdv2-public.intel.com/667068/mnl_avalon_spec-683091-667068.pdf).
