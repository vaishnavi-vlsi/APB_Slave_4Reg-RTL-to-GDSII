# APB Slave (4 Registers) — RTL to GDSII

32-bit AMBA APB Slave implementation with 4 memory-mapped registers (`0x00`–`0x0C`), testbench and simulation waveform, PPA summary, and physical design layout progression.

## Repository Files
- `apb_slave_4reg.v` — 32-bit APB Slave RTL design
- `tb_apb_slave_4reg.v` — Testbench for functional verification

## PPA Summary
| Metric | Value |
| :--- | :--- |
| **Total Cells** | 363 |
| **Area** | 9325.07 µm² |
| **Total Power** | 108.9 µW |

## Functional Verification
![Waveform](waveform.png)

## Physical Design Visuals
### PPA Metrics
![PPA Metrics](ppa_metrics.png)

### Floorplan
![Floorplan](floorplan.png)

### Clock Tree Synthesis (CTS)
![CTS](cts.png)

### Routing
![Routing](routing.png)

### GDSII Layout
![GDSII](GDSII.png)
