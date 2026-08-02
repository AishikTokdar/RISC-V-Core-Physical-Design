"""Runner integration checks with isolated fake tools, never Cadence execution."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASH = os.environ.get("BASH_BIN") or shutil.which("bash")


@unittest.skipUnless(BASH, "Set BASH_BIN to a Bash executable")
class FlowRunnerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="riscv flow test ")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name) / "project"
        self.root.mkdir()
        shutil.copy2(ROOT / "run_flow.sh", self.root)
        for directory in ["scripts", "constraints", "config", "rtl", "libs", "bin"]:
            (self.root / directory).mkdir()
        for name in ["scripts/synthesis.tcl", "scripts/lec.tcl", "scripts/pnr.tcl", "scripts/sta.tcl", "constraints/picorv32.sdc", "config/pnr_setup.tcl", "config/sta_setup.tcl", "config/mmmc.tcl", "rtl/picorv32.v", "libs/sky130_fd_sc_hd__tt_025C_1v80.lib", "sky130_fd_sc_hd.lef"]:
            (self.root / name).write_text("fixture input\n")
        self.calls = self.root / "tool-calls.txt"
        self.env = os.environ.copy()
        # Bash interprets this as a POSIX path after converting the Python path.
        self.env["PATH"] = str(self.root / "bin") + os.pathsep + self.env.get("PATH", "")
        self.env["MOCK_MODE"] = "success"
        for tool in ["genus", "lec", "innovus", "tempus"]:
            script = self.root / "bin" / tool
            script.write_text(r'''#!/usr/bin/env bash
set -eu
printf '%s\n' "$(basename "$0")" >> "$FLOW_ROOT/tool-calls.txt"
[[ "${MOCK_MODE:-}" != process-failure ]] || exit 23
[[ "${MOCK_MODE:-}" != no-output ]] || exit 0
case "$(basename "$0")" in
    genus)
        printf 'netlist\n' > 1.Genus/4.Synthesized_Netlist/synthesized_netlist.v
        printf 'sdc\n' > 1.Genus/5.Output_SDC/picorv32_out.sdc
        for report in area power timing report_qor; do printf 'report\n' > "1.Genus/2.Reports/$report.rpt"; done ;;
    lec)
        case "${MOCK_MODE:-}" in
            lec-fail) printf 'Compare Results: FAIL\n' > 2.LEC/lec_verification_report.txt ;;
            ambiguous) printf 'Compare Results: PASS\nCompare Results: FAIL\n' > 2.LEC/lec_verification_report.txt ;;
            no-pass) printf 'Report generated\n' > 2.LEC/lec_verification_report.txt ;;
            *) printf 'Compare Results: PASS\n' > 2.LEC/lec_verification_report.txt ;;
        esac ;;
    innovus)
        for ext in v sdc spef; do printf 'postroute\n' > "3.Innovus/picorv32_postroute.$ext"; done ;;
    tempus)
        for report in setup hold coverage clocks constraints; do printf 'timing report\n' > "6.Tempus/$report.rpt"; done ;;
esac
''', newline="\n")
            script.chmod(0o755)

    def run_flow(self, *args, cwd=None):
        return subprocess.run([BASH, str(self.root / "run_flow.sh"), *args], cwd=cwd or self.root, env=self.env, capture_output=True, text=True)

    def test_help_needs_no_inputs(self):
        shutil.rmtree(self.root / "libs")
        result = self.run_flow("--help")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("--from-run", result.stdout)
        self.assertFalse(self.calls.exists())

    def test_shell_syntax(self):
        result = subprocess.run([BASH, "-n", str(self.root / "run_flow.sh")], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_preflight_reports_missing_files_without_running_tools(self):
        (self.root / "rtl/picorv32.v").unlink()
        (self.root / "config/pnr_setup.tcl").unlink()
        result = self.run_flow("--check")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Golden RTL", result.stderr)
        self.assertIn("Innovus timing", result.stderr)
        self.assertFalse(self.calls.exists())
        self.assertFalse((self.root / "runs").exists())

    def test_valid_preflight_creates_no_outputs(self):
        result = self.run_flow("--check")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(self.calls.exists())
        self.assertFalse((self.root / "runs").exists())

    def test_zero_exit_without_outputs_is_failure(self):
        self.env["MOCK_MODE"] = "no-output"
        result = self.run_flow("--run-dir", "run")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Expected output missing", result.stderr)
        self.assertEqual(self.calls.read_text().splitlines(), ["genus"])

    def test_full_run_preserves_archive_and_writes_stage_status(self):
        archive = self.root / "3.Innovus/picorv32_postroute.v"
        archive.parent.mkdir()
        archive.write_text("archived result\n")
        result = self.run_flow("--run-dir", "run")
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertEqual(archive.read_text(), "archived result\n")
        self.assertEqual(self.calls.read_text().splitlines(), ["genus", "lec", "innovus", "tempus"])
        self.assertEqual(len((self.root / "run/stages.csv").read_text().splitlines()), 5)
        self.assertTrue((self.root / "run/6.Tempus/coverage.rpt").is_file())

    def test_lec_failure_or_unrecognized_report_stops_pipeline(self):
        for mode in ["lec-fail", "ambiguous", "no-pass"]:
            with self.subTest(mode=mode):
                self.env["MOCK_MODE"] = mode
                self.calls.unlink(missing_ok=True)
                result = self.run_flow("--run-dir", mode)
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(self.calls.read_text().splitlines(), ["genus", "lec"])

    def test_process_failure_retains_console_log(self):
        self.env["MOCK_MODE"] = "process-failure"
        result = self.run_flow("--run-dir", "failed-run")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Retained workspace", result.stderr)
        self.assertTrue((self.root / "failed-run/logs/synthesis.console.log").is_file())

    def test_existing_output_is_never_reused(self):
        output = self.root / "existing"
        output.mkdir()
        (output / "sentinel").write_text("keep")
        result = self.run_flow("--run-dir", "existing")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.calls.exists())
        self.assertEqual((output / "sentinel").read_text(), "keep")

    def test_sta_only_copies_existing_artifacts_without_rtl(self):
        shutil.rmtree(self.root / "rtl")
        prior = self.root / "prior/3.Innovus"
        prior.mkdir(parents=True)
        for ext in ["v", "sdc", "spef"]:
            (prior / f"picorv32_postroute.{ext}").write_text("input " + ext)
        result = self.run_flow("--stage", "sta", "--from-run", "prior", "--run-dir", "sta-only")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.calls.read_text().splitlines(), ["tempus"])
        self.assertEqual((self.root / "sta-only/3.Innovus/picorv32_postroute.v").read_text(), "input v")

    def test_invalid_arguments_are_rejected(self):
        for args in [["--stage", "invalid"], ["--stage"], ["--unknown"], ["--stage", "sta"]]:
            with self.subTest(args=args):
                self.assertNotEqual(self.run_flow(*args).returncode, 0)
        self.assertFalse(self.calls.exists())

    def test_absolute_runner_from_another_directory(self):
        result = self.run_flow("--stage", "synthesis", "--run-dir", "external-output", cwd=self.root.parent)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue((self.root.parent / "external-output/1.Genus/2.Reports/area.rpt").is_file())
        self.assertFalse((self.root / "external-output").exists())


if __name__ == "__main__":
    unittest.main()
