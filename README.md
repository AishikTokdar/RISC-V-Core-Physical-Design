# RTL-to-GDSII Implementation of a 32-bit RISC-V Core

Physical implementation of **PicoRV32** using **Cadence EDA tools** and the **SkyWater 130 nm standard cell library** (`sky130_fd_sc_hd`). The implemented top module is `picorv32_main`.

This repository contains synthesis reports, equivalence-check screenshots, physical design views, timing reports, post-route netlist and parasitics, and an exported GDSII layout. The results below distinguish synthesis estimates from physical implementation measurements.

## Results at a Glance

**100 MHz target Â· 6,459 reported standard cells Â· 69,708.105 ÂµmÂ² reported cell area Â· 8.998 mW estimated power**

![Final routed PicoRV32 layout in Cadence Innovus](3.Innovus/1.Layout/innovus_layout_final.png)

*Final routed layout of the PicoRV32 core, showing the power distribution network and routed interconnects.*

| Parameter | Highlighted result | Source |
| :--- | :--- | :--- |
| Clock frequency / period | **100 MHz / 10 ns** | [Clock report](6.Tempus/clocks.rpt) |
| Setup slack | **+0.088 ns** | [Tempus setup report](6.Tempus/setup.rpt) |
| Setup WNS / TNS | **+0.089 ns / 0.000 ns** | [Innovus setup summary](3.Innovus/2.Setup_and_Hold_Mode/setup_mode.png) |
| Hold WNS / TNS | **+0.431 ns / 0.000 ns** | [Innovus hold summary](3.Innovus/2.Setup_and_Hold_Mode/hold_mode.png) |
| Standard cell count | **6,459 cells** | [Genus QoR report](1.Genus/2.Reports/report_qor.rpt) |
| Standard cell area | **69,708.105 ÂµmÂ²** | [Genus area report](1.Genus/2.Reports/area.rpt) |
| Estimated total power | **8.99801 mW** | [Genus power report](1.Genus/2.Reports/power.rpt) |
| Estimated dynamic power | **8.98860 mW** | Internal + switching power in the Genus report |
| Estimated leakage power | **0.00941532 mW** | Leakage subtotal in the Genus report |
| Logic equivalence | **PASS** | [Conformal verification report](2.LEC/3_report_verification.png) |
| Physical DRC | **0 reported violations** | [DRC report](5.PVS/DRC_Report.rpt) |
| LVS | **PASSED** | [LVS report](5.PVS/LVS_Report.rpt) |
| Routing overflow | **0.00% horizontal and vertical** | Innovus setup and hold summaries |
| Layout density | **78.086%** | Innovus setup and hold summaries |
| GDSII export | **Layout file included** | [picorv32.gds](7.GDSII_Export/picorv32.gds) |

Cell count, area, and power above are the reported **synthesis results**. Setup and hold margins are presented from the linked **physical implementation and timing reports**. The Genus text reports use the **`tt_100C_1v80`** operating condition: typical process, 100 Â°C, and 1.80 V.

## Contents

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
    A[PicoRV32 RTL] --> B[Genus: synthesis]
    B --> C[Conformal: logic equivalence]
    C --> D[Innovus: floorplan and power grid]
    D --> E[Placement and optimization]
    E --> F[Clock tree synthesis]
    F --> G[Routing and parasitic extraction]
    G --> H[Tempus: timing analysis]
    G --> I[Physical DRC and LVS]
    G --> J[GDSII export]
```

The design flow combines synthesis, logic equivalence checking, floorplanning, power planning, placement, clock tree synthesis, routing, timing analysis, physical verification, and GDSII export.

## Synthesis Results

Genus maps the RTL to Sky130 standard cells. The [QoR report](1.Genus/2.Reports/report_qor.rpt) records **30.1 ps critical-path slack**, **zero TNS**, and **zero violating paths** at synthesis. This synthesis margin is distinct from the post-route Tempus setup slack above.

### Area and Power

- **Area:** 69,708.105 ÂµmÂ² of synthesized standard cells.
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

### Required Inputs and Tools

Use a Linux environment with licensed **Cadence Genus, Conformal LEC, Innovus, and Tempus** available in `PATH`. The saved reports identify Genus 21.14, Innovus 21.15, and Tempus 21.18. Physical verification uses the corresponding verification tools and technology rule decks.

1. **Prepare the RTL.** Place the source at `rtl/picorv32.v` and configure the top module as `picorv32_main`.
2. **Prepare the technology inputs.** The example scripts expect `libs/sky130_fd_sc_hd__tt_025C_1v80.lib` and `sky130_fd_sc_hd.lef` at the repository root. Configure the technology LEF, cell LEF, and cell GDS inputs for your installation. The runner checks these example file paths before launching a stage; update its input list if you change the script paths.
3. **Select the analysis corner.** Set the timing libraries and analysis views for your chosen process, voltage, and temperature.
4. **Configure timing constraints.** Review [the input SDC](constraints/picorv32.sdc), [exported synthesis SDC](1.Genus/5.Output_SDC/picorv32_out.sdc), and [post-route SDC](3.Innovus/picorv32_postroute.sdc) for the intended run.
5. **Configure the lab environment.** Load tool modules, export license variables, and set tool paths in your shell before invoking [run_flow.sh](run_flow.sh). Use a separate working copy for new runs.

The RTL, PDK libraries, MMMC analysis-view configuration, and physical verification rule decks are not included. The Tcl files are example starting points and require installation-specific setup; they do not reproduce the saved results without those inputs. The saved text reports identify September 2025 runs, while the example synthesis script selects a 25 °C library and the saved Genus reports identify a 100 °C corner. Select the intended corner consistently before rerunning. Upstream PicoRV32 uses the `picorv32` module name; supply the project-specific `picorv32_main` top or adapt the scripts and constraints to your RTL.

RTL and PDK source links are listed in [References](#references).

### Automated Synthesis Through Timing Analysis

Run the four-stage flow from the repository root:

```bash
chmod +x run_flow.sh
./run_flow.sh
```

The runner resolves paths relative to its own directory, checks tool availability and required local input files, creates output directories, and invokes **synthesis, logic equivalence, place and route, and static timing analysis**, with tool logs in `logs/`. These checks do not validate a complete PDK or timing-view configuration. A successful process exit does not by itself establish equivalence or timing closure; inspect the generated reports.

Shell syntax can be checked without running the EDA tools:

```bash
bash -n run_flow.sh
```

### Run Individual Stages

Create the output directories before running individual stages.

| Stage | Script | Invocation from repository root |
| :--- | :--- | :--- |
| Synthesis | [synthesis.tcl](scripts/synthesis.tcl) | `genus -files scripts/synthesis.tcl -log logs/genus.log` |
| Logic equivalence | [lec.tcl](scripts/lec.tcl) | `lec -dofile scripts/lec.tcl -nogui -log logs/lec.log` |
| Place and route | [pnr.tcl](scripts/pnr.tcl) | `innovus -files scripts/pnr.tcl -log logs/innovus.log` |
| Static timing analysis | [sta.tcl](scripts/sta.tcl) | `tempus -files scripts/sta.tcl -log logs/tempus.log` |

### Physical Verification and Export

Run DRC and LVS in the configured verification environment using the layout, reference netlist, and appropriate technology decks. Export GDSII from the initialized Innovus session using your installation's stream-out setup, including the layer map and matching standard-cell GDS libraries.

The exported project layout is available at [7.GDSII_Export/picorv32.gds](7.GDSII_Export/picorv32.gds).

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
|-- constraints/                  # Example input SDC
|-- scripts/                      # Synthesis, LEC, PnR, and STA Tcl scripts
|-- .gitignore
|-- LICENSE
|-- README.md
`-- run_flow.sh                   # Four-stage runner
```

Create `rtl/` and `libs/` for the local design inputs; the runner writes runtime logs to `logs/`.

## References

- [PicoRV32 RTL source](https://github.com/YosysHQ/picorv32)
- [SkyWater PDK source](https://github.com/google/skywater-pdk)
- [Cadence Design Systems](https://www.cadence.com/en_US/home.html)
- [Repository license](LICENSE)
