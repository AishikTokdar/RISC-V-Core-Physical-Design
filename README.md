# RTL-to-GDSII Implementation of a 32-bit RISC-V Core

Physical implementation of **PicoRV32** using **Cadence EDA tools** and the **SkyWater 130 nm standard cell library** (`sky130_fd_sc_hd`). The implemented top module is `picorv32_main`.

This repository contains synthesis reports, equivalence-check screenshots, physical design views, timing reports, post-route netlist and parasitics, and an exported GDSII layout. The results below distinguish synthesis estimates from physical implementation measurements.

## Results at a Glance

**100 MHz target · 6,459 reported standard cells · 69,708.105 µm² reported cell area · 8.998 mW estimated power**

| Parameter | Highlighted result | Source |
| :--- | :--- | :--- |
| Clock frequency / period | **100 MHz / 10 ns** | [Clock report](6.Tempus/clocks.rpt) |
| Setup slack | **+0.088 ns** | [Tempus setup report](6.Tempus/setup.rpt) |
| Setup WNS / TNS | **+0.089 ns / 0.000 ns** | [Innovus setup summary](3.Innovus/2.Setup_and_Hold_Mode/setup_mode.png) |
| Hold WNS / TNS | **+0.431 ns / 0.000 ns** | [Innovus hold summary](3.Innovus/2.Setup_and_Hold_Mode/hold_mode.png) |
| Standard cell count | **6,459 cells** | [Genus QoR report](1.Genus/2.Reports/report_qor.rpt) |
| Standard cell area | **69,708.105 µm²** | [Genus area report](1.Genus/2.Reports/area.rpt) |
| Estimated total power | **8.99801 mW** | [Genus power report](1.Genus/2.Reports/power.rpt) |
| Estimated dynamic power | **8.98860 mW** | Internal + switching power in the Genus report |
| Estimated leakage power | **0.00941532 mW** | Leakage subtotal in the Genus report |
| Logic equivalence | **PASS** | [Conformal verification report](2.LEC/3_report_verification.png) |
| Physical DRC | **0 reported violations** | [DRC report](5.PVS/DRC_Report.rpt) |
| LVS | **PASSED** | [LVS report](5.PVS/LVS_Report.rpt) |
| Routing overflow | **0.00% horizontal and vertical** | Innovus setup and hold summaries |
| Layout density | **78.086%** | Innovus setup and hold summaries |
| GDSII export | **Layout file included** | [picorv32.gds](7.GDSII_Export/picorv32.gds) |

Cell count, area, and power above are the reported **synthesis results**. Setup and hold margins are presented from the linked **physical implementation and timing reports**. The Genus text reports use the **`tt_100C_1v80`** operating condition: typical process, 100 °C, and 1.80 V.

![Final routed PicoRV32 layout in Cadence Innovus](3.Innovus/1.Layout/innovus_layout_final.png)

*Final routed layout of the PicoRV32 core, showing the power distribution network and routed interconnects.*

## Start Here

| Your goal | Documentation |
| :--- | :--- |
| Understand the highlighted metrics | [Results and report reference](docs/RESULTS.md) |
| Set up RTL, libraries, Cadence and timing views | [Getting Started](docs/GETTING_STARTED.md) |
| Run all stages, rerun one stage, or troubleshoot | [Running the Flow](docs/RUNNING.md) |
| Integrate the processor or prepare a physical handoff | [Integration and Handoff](docs/INTEGRATION.md) |

```bash
git clone https://github.com/AishikTokdar/RISC-V-Core-Physical-Design.git
cd RISC-V-Core-Physical-Design
bash run_flow.sh --help
```

After completing the lab setup in [Getting Started](docs/GETTING_STARTED.md):

```bash
bash run_flow.sh --check
bash run_flow.sh --run-dir runs/first-run
```

Each run writes to a fresh output workspace and retains its logs and reports. For this ASIC core, deployment means **SoC integration or physical layout handoff**; follow the integration guide for the required interfaces and deliverables.

## Contents

- [Start Here](#start-here)
- [Design Flow](#design-flow)
- [Synthesis Results](#synthesis-results)
- [Logic Equivalence Results](#logic-equivalence-results)
- [Implementation Gallery](#implementation-gallery)
- [Timing Results](#timing-results)
- [Physical Verification and GDSII](#physical-verification-and-gdsii)
- [Reproduction Guide](#reproduction-guide)
- [Repository Structure](#repository-structure)
- [References](#references)

## Design Flow

```mermaid
flowchart TD
    A[RTL + Sky130 libraries + lab configuration] --> P[run_flow.sh --check]
    P --> B
    subgraph Automated[Four-stage runner: new workspace in runs/]
        B[1. Genus: synthesis + netlist + SDC] --> C[2. Conformal: equivalence report]
        C --> D[3. Innovus: floorplan, power, placement, CTS, routing]
        D --> H[4. Tempus: setup, hold, coverage and constraints]
    end
    D --> I[Post-route netlist + SDC + SPEF]
    I --> V[Lab physical verification + GDSII stream-out]
    H --> V
    V --> J[Reviewed physical handoff]
    A --> S[RTL and SoC integration]
```

The runner automates synthesis through timing analysis. [Running the Flow](docs/RUNNING.md) maps each stage to its inputs and output files. [Integration and Handoff](docs/INTEGRATION.md) covers the physical verification, stream-out and system-integration steps.

## Synthesis Results

Genus maps the RTL to Sky130 standard cells. The [QoR report](1.Genus/2.Reports/report_qor.rpt) records **30.1 ps critical-path slack**, **zero TNS**, and **zero violating paths** at synthesis. This synthesis margin is distinct from the post-route Tempus setup slack above.

### Area and Power

- **Area:** 69,708.105 µm² of synthesized standard cells.
- **Registers:** 7.52043 mW, or 83.58% of estimated total power.
- **Combinational logic:** 1.47758 mW, or 16.42% of estimated total power.
- **Power components:** 7.84879 mW internal, 1.13981 mW switching, and 0.00941532 mW leakage.

The power breakdown highlights registers as the largest contributor, accounting for **83.58%** of the synthesis power estimate.

Source reports: [area](1.Genus/2.Reports/area.rpt), [power](1.Genus/2.Reports/power.rpt), [timing](1.Genus/2.Reports/timing.rpt), and [QoR](1.Genus/2.Reports/report_qor.rpt).

| Power report view | Mapped standard cells |
| :---: | :---: |
| ![Genus detailed power report](1.Genus/2.Reports/power_detail_report.png) | ![Genus mapped gate report](1.Genus/2.Reports/report_mapped_gates.png) |

### Gate-Level Schematics

![Static synthesized gate-level schematic overview](1.Genus/1.Schematic_Images/gui_schematic.gif)

*Gate-level schematic overview. The views below highlight individual regions of the synthesized logic.*

| Schematic view 1 | Schematic view 2 |
| :---: | :---: |
| ![Synthesized schematic region 1](1.Genus/1.Schematic_Images/Schematic_1.png) | ![Synthesized schematic region 2](1.Genus/1.Schematic_Images/Schematic_2.png) |
| **Schematic view 3** | **Schematic view 4** |
| ![Synthesized schematic region 3](1.Genus/1.Schematic_Images/Schematic_3.png) | ![Synthesized schematic region 4](1.Genus/1.Schematic_Images/Schematic_4.png) |

### Synthesis Timing Debug

| Path distribution | Selected path detail |
| :---: | :---: |
| ![Genus timing path distribution](1.Genus/3.Timing_Images/1_timing_debug.png) | ![Genus selected timing path debug](1.Genus/3.Timing_Images/2_timing_debug.png) |

Outputs: [synthesized netlist](1.Genus/4.Synthesized_Netlist/synthesized_netlist.v) and [exported SDC](1.Genus/5.Output_SDC/picorv32_out.sdc).

## Logic Equivalence Results

Conformal compares the golden RTL with the revised synthesized netlist. The verification report records **Compare Results: PASS**, and the statistics view shows **307 equivalent primary outputs** and **1,557 equivalent mapped state points**.

![Conformal verification report](2.LEC/3_report_verification.png)

*Verification summary from the Conformal session.*

| Golden and revised designs | Compare report |
| :---: | :---: |
| ![Conformal golden and revised comparison](2.LEC/1_compare_golden_revised.png) | ![Conformal comparison report](2.LEC/2_compare_report.png) |
| **Comparison data** | **Design statistics** |
| ![Conformal comparison data](2.LEC/4_report_compare_data.png) | ![Conformal design statistics](2.LEC/5_report_statistics.png) |

## Implementation Gallery

Explore the Innovus layout through floorplan, power-grid, placement, clock-tree, routing, and physical-cell views. The full routed overview appears at the top of this README.

### 1. Floorplan

![PicoRV32 floorplan in Innovus](3.Innovus/1.Layout/innovus_step1_floorplan.png)

*Floorplan view showing the core boundary, cell rows, and placement outlines.*

### 2. Power Grid

![Power grid and standard cell rails](3.Innovus/1.Layout/innovus_step2_powergrid.png)

*Power distribution structures in the layout.*

### 3. Placement

![Placed standard cells in Innovus](3.Innovus/1.Layout/innovus_step3_placement.png)

*Standard cell placement within the core.*

### 4. Clock Tree Synthesis

![Layout after clock tree synthesis](3.Innovus/1.Layout/innovus_step4_cts.png)

*Layout detail showing clock-tree instances and interconnects.*

![Clock tree topology in Cadence Clock Tree Debugger](4.CTS/CTS.png)

*Clock tree debugger view showing the clock distribution hierarchy.*

### 5. Routing

![Routed standard cell interconnects](3.Innovus/1.Layout/innovus_step5_routing.png)

*Detailed routed interconnect view.*

### 6. Physical Cells

![Physical cell layout detail](3.Innovus/1.Layout/innovus_step6_physical_cells.png)

*Physical cell detail captured during implementation.*

### 7. GDSII Export View

![Layout detail associated with GDSII export](3.Innovus/1.Layout/innovus_step7_gds_export.png)

*Routed layout detail accompanying the exported [GDSII layout](7.GDSII_Export/picorv32.gds).*

## Timing Results

### Innovus Setup and Hold

![Innovus setup timing and design-rule summary](3.Innovus/2.Setup_and_Hold_Mode/setup_mode.png)

*Setup WNS: **+0.089 ns**; TNS: **0.000 ns**; **zero setup-violating paths** in the displayed timing summary.*

![Innovus hold timing summary](3.Innovus/2.Setup_and_Hold_Mode/hold_mode.png)

*Hold WNS: +0.431 ns; TNS: 0.000 ns; zero hold-violating paths in the displayed view. Both summaries show 78.086% density and zero horizontal/vertical routing overflow.*

### Tempus Static Timing Analysis

The [Tempus setup report](6.Tempus/setup.rpt) records **+0.088 ns** slack at a **10 ns clock period**. The ten reported setup paths have positive slack, ranging from **+0.088 ns to +0.760 ns**.

| Timing path distribution | Hold timing debug view |
| :---: | :---: |
| ![Tempus timing debug view 1](6.Tempus/1_timing_debug.png) | ![Tempus timing debug view 2](6.Tempus/2_timing_debug.png) |

The debug views show path distributions and individual path details. The hold-oriented view displays **+0.431 ns** minimum slack.

Timing reports: [setup paths](6.Tempus/setup.rpt), [additional timing report](6.Tempus/timing.rpt), and [clock definitions](6.Tempus/clocks.rpt).

## Physical Verification and GDSII

| Artifact | Reported outcome |
| :--- | :--- |
| [DRC report](5.PVS/DRC_Report.rpt) | Generated by Innovus; zero total violations, shorts, spacing errors, or enclosure errors |
| [LVS report](5.PVS/LVS_Report.rpt) | Header identifies Pegasus LVS; netlist, device, and connectivity comparisons passed |
| [GDSII layout](7.GDSII_Export/picorv32.gds) | Exported physical layout of picorv32_main |
| [Post-route netlist](3.Innovus/picorv32_postroute.v) | Gate-level physical implementation netlist |
| [Post-route SDC](3.Innovus/picorv32_postroute.sdc) | Exported timing constraints |
| [Post-route SPEF](3.Innovus/picorv32_postroute.spef) | Extracted interconnect parasitics |

The physical verification reports record **zero DRC violations** and **passing LVS comparisons**. The implementation deliverables include the post-route Verilog netlist, timing constraints, extracted parasitics, and GDSII layout.

## Reproduction Guide

Use a **Linux lab environment** with licensed **Genus, Conformal LEC, Innovus and Tempus**, the selected RTL top, and Cadence-compatible Sky130 technology inputs. The [setup guide](docs/GETTING_STARTED.md) lists every default path, top-module choice, timing constraint and tool setup file.

1. Prepare the RTL, Liberty, cell/technology LEFs, and extraction inputs.
2. Copy and edit the [Innovus setup](config/pnr_setup.tcl.example), [MMMC views](config/mmmc.tcl.example), and [Tempus setup](config/sta_setup.tcl.example) for your lab.
3. Load the licensed tools, then run preflight and execute the selected stages.

```bash
bash run_flow.sh --check
bash run_flow.sh --run-dir runs/full-01
```

To analyze the saved post-route design using your matching Tempus configuration:

```bash
bash run_flow.sh --check --stage sta --from-run .
bash run_flow.sh --stage sta --from-run . --run-dir runs/archive-sta-01
```

Run outputs include stage logs, synthesis reports/netlist/SDC, the LEC verification report, post-route netlist/SDC/SPEF, and separate setup, hold, coverage, clock and constraint reports. The [output map and troubleshooting reference](docs/RUNNING.md#output-map) explains where to find them and how to interpret completion.

The [handoff guide](docs/INTEGRATION.md) describes standard-cell GDS libraries, stream-out mapping, physical verification and packaging. The [results guide](docs/RESULTS.md) explains units, clock period, slack, power and area.

## Repository Structure

```text
RISC-V-Core-Physical-Design/
|-- 1.Genus/
|   |-- 1.Schematic_Images/       # Single-frame GIF and four schematic views
|   |-- 2.Reports/                # Area, power, timing, QoR, and report images
|   |-- 3.Timing_Images/          # Two synthesis timing debug views
|   |-- 4.Synthesized_Netlist/    # Synthesized gate-level netlist
|   `-- 5.Output_SDC/             # Exported synthesis constraints
|-- 2.LEC/                        # Five Conformal screenshots
|-- 3.Innovus/
|   |-- 1.Layout/                 # Final layout and seven implementation views
|   |-- 2.Setup_and_Hold_Mode/    # Setup and hold summary screenshots
|   |-- picorv32_postroute.v
|   |-- picorv32_postroute.sdc
|   `-- picorv32_postroute.spef
|-- 4.CTS/                        # Clock tree debugger screenshot
|-- 5.PVS/                        # Physical DRC and LVS report summaries
|-- 6.Tempus/                     # Setup paths, clocks, constraints, debug views
|-- 7.GDSII_Export/               # Exported picorv32.gds
|-- config/                       # Lab setup and MMMC templates
|-- docs/                         # Setup, execution, results and integration guides
|-- examples/                     # Upstream-compatible picorv32_main wrapper
|-- constraints/                  # Example input SDC
|-- scripts/                      # Synthesis, LEC, PnR, and STA Tcl scripts
|-- .gitignore
|-- LICENSE
|-- README.md
`-- run_flow.sh                   # Four-stage runner
```

Create `rtl/` and `libs/` for local design inputs. New run outputs and logs are written beneath `runs/<run-name>/`.

## References

- [PicoRV32 RTL source](https://github.com/YosysHQ/picorv32)
- [SkyWater PDK source](https://github.com/google/skywater-pdk)
- [Cadence Design Systems](https://www.cadence.com/en_US/home.html)
- [Repository license](LICENSE)
