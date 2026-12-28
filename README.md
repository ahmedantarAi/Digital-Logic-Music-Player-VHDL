# Digital Logic Music Player with LEDs (74LS TTL + Structural VHDL)

> 🏆 **Best Project Award Winner** — Digital Logic Design (`CCS2102` / `CE216`), AASTMT CCIT (Fall 2026)

A microcontroller-free, pure **74LS TTL hardware melody sequencer** paired with a **cycle-accurate structural VHDL digital twin** verified in **NI Multisim** and **GHDL / EPWave**.

## Hardware & Digital Twin Highlights

- **Pure 74LS TTL Architecture (4 IC Types Only):** Built using `74LS161D` (4-bit synchronous binary counter), `74LS74D` (D flip-flop), `74LS86D` (XOR gate), and `74LS139D` (dual 2-to-4 decoder).
- **2 Hz Clocked 4-Step Sequencer:** Drives 4 synchronized indicator LEDs and 4 piezo buzzers tuned to **262 Hz (C4), 330 Hz (E4), 392 Hz (G4), and 523 Hz (C5)**.
- **Real-Time Dual-Melody Toggle:** Uses `74LS86D` XOR logic to switch seamlessly between two distinct melody patterns on the fly without resetting the counter.
- **Optimized IC Count:** Active-high `~1Q` buffering eliminates the need for a separate `74LS04` hex inverter IC.
- **Cycle-Accurate VHDL Verification:** Structural VHDL model (`design.vhd`) and automated testbench (`testbench.vhd`) matching the NI Multisim Logic Analyzer waveforms cycle-for-cycle.

## Repository Structure

```text
├── vhdl/
│   ├── design.vhd                                # Structural VHDL digital twin of the 74LS TTL circuit
│   └── testbench.vhd                             # Cycle-accurate simulation testbench
├── multisim/
│   └── Music_Player_LEDs_Final.ms14              # Final NI Multisim schematic & Logic Analyzer setup
└── docs/
    └── Music_Player_LEDs_Report_With_VHDL.docx   # Complete engineering report & verification waveforms
```

## Running the VHDL Simulation (GHDL)

```bash
ghdl -a vhdl/design.vhd vhdl/testbench.vhd
ghdl -e tb_music_player
ghdl -r tb_music_player --assert-level=error --wave=wave.ghw
```

## License

MIT License — Ahmed El Sheikh
