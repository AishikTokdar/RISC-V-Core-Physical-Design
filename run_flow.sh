#!/usr/bin/env bash
# Outputs go to a fresh workspace, never the checked-in result archive.
set -euo pipefail
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
stage=all
check_only=0
run_dir=""
from_run=""
usage() {
    cat <<'USAGE'
Usage: bash run_flow.sh [--check] [--stage all|synthesis|lec|pnr|sta]
                        [--run-dir PATH] [--from-run PATH]
  --check          Check prerequisites without starting tools or writing outputs.
  --stage NAME     Run all four stages (default), or one selected stage.
  --run-dir PATH   New output directory (default: runs/<timestamp>-<pid>).
  --from-run PATH  Copy upstream outputs from a prior run for lec, pnr, or sta.
  --help           Show help. Lab setup: docs/GETTING_STARTED.md.
Relative paths use the caller's current directory. Cadence tools, licenses and
PDK files come from your lab. Configure config/pnr_setup.tcl and sta_setup.tcl.
USAGE
}
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }
while (($#)); do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --check) check_only=1; shift ;;
        --stage|--run-dir|--from-run)
            (($# >= 2)) || die "$1 requires a value."
            case "$1" in
                --stage) stage="$2" ;; --run-dir) run_dir="$2" ;; --from-run) from_run="$2" ;;
            esac
            shift 2 ;;
        *) die "Unknown argument '$1'. Use --help." ;;
    esac
done
case "$stage" in all|synthesis|lec|pnr|sta) ;; *) die "Unknown stage '$stage'." ;; esac
if [[ "$stage" == all ]]; then stages=(synthesis lec pnr sta); else stages=("$stage"); fi
if [[ "$stage" == all || "$stage" == synthesis ]]; then
    [[ -z "$from_run" ]] || die '--from-run is for lec, pnr, or sta.'
else
    [[ -n "$from_run" ]] || die "--stage $stage requires --from-run PATH."
    [[ -d "$from_run" ]] || die "Input run directory does not exist: $from_run"
    from_run="$(cd -- "$from_run" && pwd)"
fi
errors=0
check_file() {
    if [[ -r "$1" && -s "$1" ]]; then printf '[OK] %s\n' "$2";
    else printf '[MISSING] %s: %s\n' "$2" "$1" >&2; errors=$((errors + 1)); fi
}
check_tool() {
    if command -v "$1" >/dev/null 2>&1; then printf '[OK] Tool: %s\n' "$1";
    else printf '[MISSING] Tool: %s (load your lab module / PATH)\n' "$1" >&2; errors=$((errors + 1)); fi
}
printf 'Checking %s prerequisites...\n' "$stage"
check_file "$repo_dir/libs/sky130_fd_sc_hd__tt_025C_1v80.lib" 'Sky130 Liberty library'
for selected in "${stages[@]}"; do
    case "$selected" in
        synthesis)
            check_tool genus
            check_file "$repo_dir/rtl/picorv32.v" 'RTL with picorv32_main top'
            check_file "$repo_dir/constraints/picorv32.sdc" 'Input SDC' ;;
        lec)
            check_tool lec
            check_file "$repo_dir/rtl/picorv32.v" 'Golden RTL'
            if [[ "$stage" != all ]]; then check_file "$from_run/1.Genus/4.Synthesized_Netlist/synthesized_netlist.v" 'Synthesized netlist'; fi ;;
        pnr)
            check_tool innovus
            check_file "$repo_dir/sky130_fd_sc_hd.lef" 'Cell LEF'
            check_file "$repo_dir/config/pnr_setup.tcl" 'Innovus timing / technology setup'
            if [[ "$stage" != all ]]; then
                check_file "$from_run/1.Genus/4.Synthesized_Netlist/synthesized_netlist.v" 'Synthesized netlist'
                check_file "$from_run/1.Genus/5.Output_SDC/picorv32_out.sdc" 'Synthesized SDC'
            fi ;;
        sta)
            check_tool tempus
            check_file "$repo_dir/config/sta_setup.tcl" 'Tempus library setup'
            if [[ "$stage" != all ]]; then
                for extension in v sdc spef; do check_file "$from_run/3.Innovus/picorv32_postroute.$extension" "Post-route .$extension"; done
            fi ;;
    esac
done
((errors == 0)) || die "$errors prerequisite(s) missing. Follow docs/GETTING_STARTED.md, then repeat --check."
printf '[OK] Selected prerequisite files and executables are available.\n'
if ((check_only)); then
    printf 'Preflight complete; no EDA process started. Validate licenses and PDK setup in your lab.\n'
    exit 0
fi
[[ -n "$run_dir" ]] || run_dir="$repo_dir/runs/$(date -u +%Y%m%dT%H%M%SZ)-$$"
[[ ! -e "$run_dir" ]] || die "Output path already exists: $run_dir. Choose a new --run-dir."
mkdir -p -- "$run_dir"
run_dir="$(cd -- "$run_dir" && pwd)"
export FLOW_ROOT="$repo_dir" FLOW_RUN_DIR="$run_dir"
mkdir -p "$run_dir"/{logs,1.Genus/2.Reports,1.Genus/4.Synthesized_Netlist,1.Genus/5.Output_SDC,2.LEC,3.Innovus,6.Tempus}
cp -R -- "$repo_dir/scripts" "$run_dir/scripts"
cp -R -- "$repo_dir/constraints" "$run_dir/constraints"
ln -s -- "$repo_dir/libs" "$run_dir/libs"
if [[ -d "$repo_dir/rtl" ]]; then ln -s -- "$repo_dir/rtl" "$run_dir/rtl"; fi
if [[ -r "$repo_dir/sky130_fd_sc_hd.lef" ]]; then ln -s -- "$repo_dir/sky130_fd_sc_hd.lef" "$run_dir/sky130_fd_sc_hd.lef"; fi
if [[ -n "$from_run" ]]; then
    case "$stage" in
        lec|pnr)
            cp -- "$from_run/1.Genus/4.Synthesized_Netlist/synthesized_netlist.v" "$run_dir/1.Genus/4.Synthesized_Netlist/"
            if [[ "$stage" == pnr ]]; then cp -- "$from_run/1.Genus/5.Output_SDC/picorv32_out.sdc" "$run_dir/1.Genus/5.Output_SDC/"; fi ;;
        sta)
            for extension in v sdc spef; do cp -- "$from_run/3.Innovus/picorv32_postroute.$extension" "$run_dir/3.Innovus/"; done ;;
    esac
fi
printf 'Stage,Status\n' > "$run_dir/stages.csv"
printf 'stage=%s\nsource=%s\nfrom_run=%s\n' "$stage" "$repo_dir" "$from_run" > "$run_dir/run-info.txt"
printf 'Output workspace: %s\n' "$run_dir"
cd -- "$run_dir"
require_outputs() {
    local output
    for output in "$@"; do [[ -s "$output" ]] || die "Expected output missing or empty: $output. See $run_dir/logs."; done
}
trap 'printf "[FAILED] Run stopped. Retained workspace: %s\n" "$run_dir" >&2' ERR
for selected in "${stages[@]}"; do
    printf '\n[RUN] %s\n' "$selected"
    case "$selected" in
        synthesis)
            genus -files scripts/synthesis.tcl -log logs/genus.log > logs/synthesis.console.log 2>&1
            require_outputs 1.Genus/4.Synthesized_Netlist/synthesized_netlist.v 1.Genus/5.Output_SDC/picorv32_out.sdc 1.Genus/2.Reports/{area,power,timing,report_qor}.rpt ;;
        lec)
            lec -dofile scripts/lec.tcl -nogui -log logs/lec.log > logs/lec.console.log 2>&1
            require_outputs 2.LEC/lec_verification_report.txt
            if grep -Eiq 'Compare[[:space:]]+Results?[[:space:]]*:[[:space:]]*(FAIL|NOT[[:space:]]+PASS)' 2.LEC/lec_verification_report.txt; then die 'LEC compare report indicates failure.'; fi
            grep -Eiq 'Compare[[:space:]]+Results?[[:space:]]*:[[:space:]]*PASS([[:space:]]|$)' 2.LEC/lec_verification_report.txt || die 'LEC PASS not confirmed; inspect the verification report.' ;;
        pnr)
            innovus -files scripts/pnr.tcl -log logs/innovus.log > logs/pnr.console.log 2>&1
            require_outputs 3.Innovus/picorv32_postroute.{v,sdc,spef} ;;
        sta)
            tempus -files scripts/sta.tcl -log logs/tempus.log > logs/sta.console.log 2>&1
            require_outputs 6.Tempus/{setup,hold,coverage,clocks,constraints}.rpt ;;
    esac
    printf '%s,outputs-produced\n' "$selected" >> stages.csv
    printf '[OK] %s outputs produced.\n' "$selected"
done
printf '\nSelected stages finished. Results: %s\n' "$run_dir"
printf 'Review timing, coverage, and electrical checks before handoff; see docs/RUNNING.md.\n'
