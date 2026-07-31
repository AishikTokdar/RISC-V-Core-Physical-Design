# RTL-to-GDSII Implementation of a 32-bit RISC-V Core

PicoRV32 implementation artifacts and example Cadence synthesis, equivalence,
place-and-route, and timing scripts for the `picorv32_main` top module.

## Running the Flow

Use Linux with licensed Genus, Conformal LEC, Innovus, and Tempus in `PATH`.
Supply the matching `rtl/picorv32.v`, Sky130 Liberty and LEF inputs, and configure
the scripts for the local technology and analysis environment before running.
The RTL, PDK, timing-view setup, and physical verification decks are not bundled.

The runner resolves paths from its own directory, so it can be invoked from any working directory. For example, from the repository root:

```bash
bash run_flow.sh
```

The runner checks executable availability and readable RTL, Liberty, and LEF inputs before starting any stage. The example Liberty path is `libs/sky130_fd_sc_hd__tt_025C_1v80.lib` and the LEF path is `sky130_fd_sc_hd.lef`. These checks do not validate a complete technology setup.

The runner invokes synthesis, equivalence checking, placement and routing, and
static timing analysis. Physical verification and GDSII export require separate
configured tool sessions. Use a separate working copy to preserve saved results.

## License

See [LICENSE](LICENSE).
