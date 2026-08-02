# Running and Troubleshooting

Complete [Getting Started](GETTING_STARTED.md) before launching Cadence. Run commands below from the repository root. An explicit `--run-dir` or `--from-run` path is interpreted relative to your current shell directory; the runner itself can be invoked from any directory.

## Run the Automated Flow

```bash
bash run_flow.sh --check
bash run_flow.sh --run-dir runs/full-01
```

The four stages run in order: **Genus synthesis -> Conformal LEC -> Innovus PnR -> Tempus STA**. The console prints the output workspace. All runtime tool output is retained in that workspace's `logs/`; separate `*.console.log` files capture stdout/stderr even when a tool fails before opening its own log.

The runner stops on a nonzero process exit, absent/empty expected outputs, or a LEC report without a recognized `Compare Results: PASS` result. `stages.csv` records stages whose required outputs were produced. A completed stage means its files exist, not that every timing or physical design constraint has closed.

## Run One Stage at a Time

```bash
bash run_flow.sh --check --stage synthesis
bash run_flow.sh --stage synthesis --run-dir runs/synth-01
bash run_flow.sh --stage lec --from-run runs/synth-01 --run-dir runs/lec-01
bash run_flow.sh --stage pnr --from-run runs/synth-01 --run-dir runs/pnr-01
bash run_flow.sh --stage sta --from-run runs/pnr-01 --run-dir runs/sta-01
```

For a single downstream stage, `--from-run` copies only that stage's upstream netlist/constraints/parasitics into a fresh workspace. The source run is preserved. Configure/validate LEC before accepting a synthesis result for physical implementation; explicit single-stage commands let an experienced user choose which stage to execute.

## Run Existing Artifacts

To analyze the checked-in post-route design with your matching Tempus setup:

```bash
bash run_flow.sh --check --stage sta --from-run .
bash run_flow.sh --stage sta --from-run . --run-dir runs/archive-sta-01
```

This path needs Tempus, the Liberty file, and `config/sta_setup.tcl`; it does not require golden RTL, Genus, LEC, or Innovus. Match the saved design's libraries, corner and constraints before comparing results. The runner copies the existing `.v`, `.sdc`, and `.spef` to the new workspace.

## Output Map

All paths below are relative to your selected run directory, such as `runs/full-01/`.

| Stage | Expected outputs | What to inspect |
| :--- | :--- | :--- |
| Synthesis | `1.Genus/4.Synthesized_Netlist/synthesized_netlist.v`; `1.Genus/5.Output_SDC/picorv32_out.sdc`; `1.Genus/2.Reports/{area,power,timing,report_qor}.rpt` | Top/cells, area, power units/activity, clock and slack |
| LEC | `2.LEC/lec_verification_report.txt` | Compare PASS, compared points, modeling warnings/black boxes |
| PnR | `3.Innovus/picorv32_postroute.{v,sdc,spef}`; saved database when emitted by Innovus | Timing/RC views, supplies, placement/routing and extraction |
| STA | `6.Tempus/{setup,hold,coverage,clocks,constraints}.rpt` | Setup AND hold, unconstrained/untested checks, clock propagation, transition/fanout/capacitance |
| Every run | `logs/`, `stages.csv`, `run-info.txt`, copied `scripts/` and `constraints/` | Failure diagnosis and run identity |

The new STA script uses `coverage.rpt` for coverage. The archived root-level `6.Tempus/timing.rpt` is a setup-path report; it is retained under its original name.

## Troubleshooting

| Symptom | Action |
| :--- | :--- |
| `[MISSING] Tool` | Load the appropriate module and verify `command -v TOOL`. Use `--stage` to check only the tool you need. |
| Missing Liberty / LEF / RTL | Follow the exact paths in Getting Started, or change the script AND runner preflight together. |
| Copied config exists but tool errors on `/path/to/...` | Edit the copied template and point every technology/extraction setting to an existing lab PDK input. |
| License checkout fails | Read the stage console log; use your lab's configured license variables and access procedure. |
| Cannot find `picorv32_main` | Use the matching RTL wrapper or consistently select the actual top across synthesis, LEC, PnR and STA. |
| Design initializes without timing views | Check `init_mmmc_file`, timing libraries and the generated SDC path in the lab setup. |
| Unknown Cadence command/option | Match the tool UI/release to your lab scripts. Use installed `help`/`man`; do not treat lexical checks as EDA validation. |
| LEC process exits zero but run stops | Inspect the text verification report. A missing PASS or explicit compare failure is a failed gate; validate the format for your Conformal release. |
| STA outputs exist but slack is negative / checks are untested | Review paths, coverage, exceptions and electrical constraints in the intended views. Iterate the design before handoff. |
| GDS viewer reports missing cell definitions | Load or merge the exact matching standard-cell GDS library. See the handoff guide. |
| Output path already exists | Choose a new `--run-dir`; preserve the previous run for comparison. |

## Stop, Retry and Preserve a Run

Interrupt the foreground tool with Ctrl+C following your lab's tool handling practice. Logs and partial outputs remain in the run directory. After fixing the issue, start a fresh run, or use `--stage` and `--from-run` to copy the required upstream outputs into a fresh workspace. Do not manually promote a partial run as a completed handoff.

Before sharing, record RTL/library revisions, corner, constraints, tool versions, configuration and file checksums. Use [the handoff procedure](INTEGRATION.md#prepare-a-physical-handoff) for packaging.

## Validate the Runner Without EDA Tools

The repository includes isolated runner tests using mock executables and temporary input files. They cover preflight, missing outputs, failure handling, the LEC PASS gate, existing-run protection, archive preservation and timing-only reruns.

```bash
python3 -m unittest discover -s tests -v
```

These tests validate orchestration, not Cadence command semantics, timing closure or physical correctness. Bash must be on `PATH`; otherwise set `BASH_BIN` to its executable path. Full flow validation requires the configured licensed lab environment.
