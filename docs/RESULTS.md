# Reading the Results

The [README results table](../README.md#results-at-a-glance) is the entry point. Every highlighted value links to a saved report or screenshot. The [implementation gallery](../README.md#implementation-gallery) includes all 27 saved images; cropped screenshots retain their result pixels while removing desktop/user paths.

## Metric Reference

| Metric | Highlighted archived value | How to read it |
| :--- | :--- | :--- |
| Frequency / period | 100 MHz / 10 ns | A 10 ns clock period corresponds to a 100 MHz target. It is not a benchmark of instructions per second. |
| Cell count | 6,459 | Number reported by the linked Genus QoR snapshot. |
| Standard-cell area | 69,708.105 um^2 | Sum of cell area in the Genus report, distinct from core/die dimensions. |
| Total power | 8.99801 mW | Genus estimate; the source report uses W, so multiply by 1,000 for mW. |
| Dynamic power | 8.98860 mW | Internal plus switching power in the text report. |
| Leakage power | 0.00941532 mW | Static leakage subtotal. |
| Setup slack | +0.088 ns | First path in the linked Tempus setup report. Positive slack means that displayed check is met. |
| Innovus setup / hold | +0.089 ns / +0.431 ns | Margins displayed in the respective timing screenshots. |
| TNS | 0.000 ns in displayed summaries | Total negative slack; read alongside violating-path count and coverage. |
| Physical DRC / LVS | Zero reported DRC violations / LVS passed | Outcomes recorded in the linked physical verification summaries. |
| Density / overflow | 78.086% / 0.00% H and V | Values displayed in the Innovus timing summaries. |

A GUI's WNS field can show zero when there is no negative slack even though listed passing paths have positive margin. Keep the path slack and negative-slack summary labels separate.

## Review a New Run

1. Open the run's `stages.csv` to see which stages produced their expected outputs.
2. Check Genus area/QoR and the actual netlist together. Record top, corner, library and constraints for that run.
3. Read the LEC verification report, including point counts and modeling conditions.
4. Check both setup and hold reports, clock propagation, analysis coverage and constraints. A few positive paths are not a substitute for complete timing coverage.
5. Inspect physical verification results against the exact exported layout and library geometry.

The highlighted README values remain attributed to their original report sources. Screenshots and reports are separate saved snapshots, so attach a run identifier when comparing them. The example 25 degrees C library setup is for a new run; do not label its output as the archived 100 degrees C synthesis result.

## Where to Find the Evidence

- Synthesis: [area](../1.Genus/2.Reports/area.rpt), [power](../1.Genus/2.Reports/power.rpt), [QoR](../1.Genus/2.Reports/report_qor.rpt), [timing](../1.Genus/2.Reports/timing.rpt).
- Timing: [Tempus setup](../6.Tempus/setup.rpt), [clocks](../6.Tempus/clocks.rpt), [constraints](../6.Tempus/constraints.rpt), and [Innovus setup/hold views](../3.Innovus/2.Setup_and_Hold_Mode/).
- Physical verification: [DRC](../5.PVS/DRC_Report.rpt) and [LVS](../5.PVS/LVS_Report.rpt).
- Layout and implementation outputs: [GDSII](../7.GDSII_Export/picorv32.gds), [post-route netlist](../3.Innovus/picorv32_postroute.v), [SDC](../3.Innovus/picorv32_postroute.sdc), and [SPEF](../3.Innovus/picorv32_postroute.spef).
