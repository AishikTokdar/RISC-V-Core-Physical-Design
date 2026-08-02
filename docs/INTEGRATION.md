# Integration and Physical Handoff

This is an ASIC core physical-design project. There is no web service, installer, FPGA bitstream, or self-contained board image to deploy. Choose RTL/SoC integration or a physical layout handoff, depending on your goal.

## Integrate the Core into an SoC

Use the selected golden RTL and its configuration for functional integration. The saved gate-level netlist is intended for the corresponding standard-cell technology, and requires matching simulation models/libraries.

| Interface | Purpose | Integration requirement |
| :--- | :--- | :--- |
| `clk`, `resetn` | Core clock and active-low reset | Provide the selected clock and reset sequence; match timing constraints. |
| `mem_valid`, `mem_instr`, `mem_ready`, `mem_addr`, `mem_wdata`, `mem_wstrb`, `mem_rdata` | Native memory interface | Supply instruction/data memory or a bus adapter and implement the handshake. |
| `trap` | Processor trap indication | Observe/report termination or fault behavior according to the system design. |
| `mem_la_*` | Look-ahead memory signals | Use only if your memory integration implements the selected configuration's timing. |
| `pcpi_*`, `irq`, `eoi`, `trace_*` | Optional extension, interrupt and trace interfaces | Match the RTL parameters; tie off or connect inputs according to that configuration. |

Consult the [upstream PicoRV32 interface and configuration documentation](https://github.com/YosysHQ/picorv32#picorv32-native-memory-interface). Provide a memory map, boot/reset address, program image, peripherals and a simulation testbench. Verify instruction execution and memory transactions before physical integration. The physical-design repository does not define those system-level choices.

For FPGA use, create a separate FPGA project with device constraints, clock/reset logic, memory/peripherals and a bitstream flow. ASIC GDSII cannot be programmed into an FPGA.

## View or Continue the Physical Design

1. Use the [GDSII layout](../7.GDSII_Export/picorv32.gds) in a GDS-capable viewer with the matching Sky130 standard-cell GDS library and layer mapping.
2. In the lab, load the matching technology/LEF/timing configuration before restoring a **new run's** Innovus database. The new PnR script writes `3.Innovus/picorv32_postroute.db` in its run directory.
3. For a timing-only continuation, use the post-route netlist, SDC and SPEF with the [STA rerun command](RUNNING.md#run-existing-artifacts).

The checked-in GDS contains references to external standard-cell definitions. Load those definitions with the design or merge the matching library GDS during stream-out to make a standalone layout package. The repository does not include a saved Innovus database for the archived implementation.

## Prepare a Physical Handoff

Use outputs from **one reviewed run**, with the chosen top name, timing modes/corners and PDK/library revision recorded.

| Deliverable | Contents |
| :--- | :--- |
| Layout | Stream-out GDSII with all required cell definitions resolved, plus layer map and top-cell name |
| Circuit | Matching post-route netlist and cell-library references |
| Timing | SDC, extracted SPEF, setup/hold, clocks, coverage and electrical-constraint reports |
| Verification | DRC/LVS run configurations, rule-deck references, input identity and result reports |
| Reproduction record | RTL revision/parameters, tool versions, technology versions, scripts/configuration and checksums |

Complete the lab's power/ground, tap/endcap/tie/filler, antenna, extraction and verification procedure, and review remaining violations or exceptions with the receiving team. DRC/LVS, power-integrity analysis and GDS stream-out are lab-controlled steps after the four-stage runner.

Place the reviewed files in a separate `handoff/` directory in your run. A packaging example for a run whose export and verification steps are complete:

```bash
cd runs/full-01
mkdir -p handoff
cp 3.Innovus/picorv32_postroute.v handoff/
cp 3.Innovus/picorv32_postroute.sdc handoff/
cp 3.Innovus/picorv32_postroute.spef handoff/
# Copy your reviewed merged GDSII, layer map and verification reports here.
cp -R 6.Tempus handoff/timing
cp stages.csv run-info.txt handoff/
find handoff -type f -exec sha256sum '{}' + > handoff.sha256
```

Preserve library and verification-deck references according to your lab's sharing rules. A successful runner process or a readable GDS file is not a fabrication approval; the receiving lab/foundry's handoff requirements determine acceptance.

## Command References

The setup examples follow Cadence's [design-import model](https://community.cadence.com/cadence_blogs_8/b/di/posts/getting-started-with-edi-11-be-aware-of-these-os-and-design-import-changes-so-your-migration-goes-smoothly), [MMMC/RC corner example](https://community.cadence.com/cadence_technology_forums/f/digital-implementation/11822/qrc-tch-file/15473), and [early/late timing-report examples](https://community.cadence.com/cadence_technology_forums/f/digital-implementation/12582/need-guidance-to-develop-a-script-to-get-the-number-of-logic-levels-from-an-encounter-timing-report/1339590). These references explain the command families; confirm the exact accepted commands in your installed tool release.
