# Getting Started

This project implements a PicoRV32 ASIC core. You can inspect its saved results with a browser and text editor, rerun the Cadence flow in a configured lab, or use its outputs for a larger SoC integration. The [README](../README.md#results-at-a-glance) is the results overview; this guide is the setup reference.

## Choose Your Starting Point

| Goal | What you need | Next step |
| :--- | :--- | :--- |
| Review metrics and layout | GitHub/browser or a local clone | [Results guide](RESULTS.md) |
| Run synthesis only | Linux Bash, licensed Genus, RTL, Liberty, SDC | Steps 1-4 below; preflight `--stage synthesis` |
| Run all four automated stages | Licensed Genus, Conformal, Innovus, Tempus and configured PDK | All steps below |
| Rerun timing on the saved design | Licensed Tempus and matching timing libraries | [Run existing artifacts](RUNNING.md#run-existing-artifacts) |
| Integrate or hand off the core | SoC environment or physical implementation tools and libraries | [Integration and handoff](INTEGRATION.md) |

## 1. Clone and Load the Tools

```bash
git clone https://github.com/AishikTokdar/RISC-V-Core-Physical-Design.git
cd RISC-V-Core-Physical-Design
bash run_flow.sh --help
```

Use Linux with Bash 4 or later and standard coreutils (`cp`, `ln`, `date`, `grep`). Load your lab's Genus, Conformal LEC, Innovus, and Tempus modules and license environment. Module names and license servers are specific to the installation. For example, if your lab uses Environment Modules:

```bash
module avail
# Load the module names supplied by your lab administrator.
# Export CDS_LIC_FILE or LM_LICENSE_FILE as directed by your license administrator.
command -v genus lec innovus tempus
```

Reports in the archive identify Genus 21.14, Innovus 21.15 and Tempus 21.18. Validate command syntax in your installed releases. Windows can be used to review the files; EDA execution is intended for the lab's supported Linux environment. A local preflight checks executable availability, not license checkout.

## 2. Prepare the RTL and Top Module

Create `rtl/` and place the **complete golden RTL** at `rtl/picorv32.v`. The scripts expect **`picorv32_main`** as the top module, with a `clk` port.

An [example picorv32_main wrapper](../examples/picorv32_main.v) is included for a **new implementation** of upstream PicoRV32 with its default parameters. It exposes the same port names expected by the scripts and keeps the upstream module unchanged. Prepare a single source file containing both modules:

```bash
mkdir -p rtl libs vendor
git clone https://github.com/YosysHQ/picorv32.git vendor/picorv32
git -C vendor/picorv32 rev-parse HEAD
cat vendor/picorv32/picorv32.v examples/picorv32_main.v > rtl/picorv32.v
```

Review the wrapper's `picorv32 core` instance and add parameter overrides for your intended reset address, extensions, counters, interrupts, and trace configuration. Add any further helper RTL to the source/read lists as required. The LEC script explicitly selects `picorv32_main` as its golden/revised root.

Record the upstream revision and parameter values with your run. The archived implementation's original RTL revision and wrapper are not supplied; the included wrapper is a starting point for new runs rather than a byte-for-byte reconstruction of that historical design. Do not substitute the synthesized netlist for golden RTL in LEC.

## 3. Prepare the Technology and Constraints

| Input | Default location | Used by |
| :--- | :--- | :--- |
| Sky130 HD Liberty | `libs/sky130_fd_sc_hd__tt_025C_1v80.lib` | Genus, LEC, Tempus; Innovus MMMC |
| Standard-cell LEF | `sky130_fd_sc_hd.lef` at repository root | Innovus |
| Technology LEF | Absolute path in local `config/pnr_setup.tcl` | Innovus |
| RC capacitance table | Absolute path in local `config/mmmc.tcl` | Innovus extraction |
| Input constraints | `constraints/picorv32.sdc` | Genus; exported SDC continues into Innovus |
| Matching cell GDS and stream-out layer map | Lab PDK locations | Physical viewing/export and handoff |
| DRC/LVS decks | Lab PDK locations | Physical verification |

Obtain the PDK files from your lab's installed [SkyWater PDK](https://github.com/google/skywater-pdk) integration. A source repository clone alone does not supply a configured Cadence RC/extraction flow. Request the Cadence-compatible technology inputs from the lab administrator.

The supplied input SDC targets a **10 ns clock**, **0.2 ns uncertainty**, **4 ns input/output delays**, **0.5 ns transition**, and **fanout 20**. These are example board/SoC timing assumptions; review them for your interfaces. The saved exported SDCs are available for inspecting the recorded run. For a new run, use one reviewed constraint set throughout.

The example library filename selects **25 degrees C, 1.80 V**. To run another corner, update the Genus/LEC library paths, runner input check, MMMC library/RC setup, and Tempus setup together. Keep the run's corner with its reports; the README's archived synthesis metrics cite their original 100 degrees C report.

## 4. Configure Innovus and Tempus

```bash
cp config/pnr_setup.tcl.example config/pnr_setup.tcl
cp config/mmmc.tcl.example config/mmmc.tcl
cp config/sta_setup.tcl.example config/sta_setup.tcl
```

Edit the copied files, replace `/path/to/...` values, and configure your installation's extraction and timing options. `pnr_setup.tcl` is sourced **before `init_design`**; it selects the technology/cell LEFs and MMMC file. The MMMC example uses the **newly synthesized SDC in the run workspace**. `sta_setup.tcl` is sourced **before reading/linking the timing netlist**. The runner provides `FLOW_ROOT` for shared inputs and `FLOW_RUN_DIR` for current outputs.

Confirm `unithd` is the placement site for the selected LEF, the routing layers match the PDK, and `VDD`/`VSS` connect to the standard-cell supply and well pins using your lab's global-net rules after `init_design`. Configure tap, endcap, tie and filler insertion as required by the technology. These physical integration settings belong to the lab PDK flow; the supplied PnR Tcl is an editable example.

The local configuration files and `rtl/`, `libs/`, `vendor/`, and `runs/` are ignored by Git. Keep license server settings in your shell, outside committed files.

## 5. Preflight and Run

```bash
bash -n run_flow.sh
bash run_flow.sh --check
bash run_flow.sh --run-dir runs/first-run
```

Preflight prints every missing file/executable and returns nonzero until those prerequisites exist. It does not create a workspace or launch tools. Tool licenses, Tcl semantics, file contents, and the PDK configuration are checked by the actual EDA processes.

A run creates the **new** `runs/first-run/` directory, copies scripts/constraints, links the shared RTL/libraries, and writes outputs there. Reusing an existing run directory is rejected. The root-level saved reports, images, netlists, and GDSII are preserved.

Continue with [running and troubleshooting](RUNNING.md), [interpreting results](RESULTS.md), and [integration and handoff](INTEGRATION.md).
