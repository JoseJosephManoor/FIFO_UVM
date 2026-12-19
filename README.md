# FIFO_UVM

A UVM verification environment for an **asynchronous FIFO** (independent write and read clocks). It has three agents (reset, write, read), a reference-model scoreboard with functional coverage, a virtual sequencer, three virtual-sequence-based tests, interface assertions, and a regression flow that produces a merged coverage report.

**Coverage report:** [FIFO UVM Coverage Report](https://josejosephmanoor.github.io/FIFO_UVM/) (the HTML in [`docs/`](docs/index.html), published with GitHub Pages)

| Merged result (3 tests, Synopsys URG) | Score |
|---|---|
| Total | 100.00 |
| Functional coverage groups (`cg_wr`, `cg_rd`, `cg_rst`) | 100.00 |
| Cover properties (4 of 4 matched) | 100.00 |

---

## DUT summary (`rtl/fifo.v`)

| Item | Value |
|---|---|
| Data width | 8 bits (`DATA_WIDTH`) |
| Depth | 16 words (`MEM_DEPTH`) |
| Clocks | `wclk` (write), `rclk` (read), independent |
| Reset | Active-high, asynchronous (`posedge reset`) |
| Pointers | `PTR_WIDTH+1` bits (extra MSB distinguishes full from empty) |

| Port | Dir | Description |
|---|---|---|
| `reset` | in | Resets both pointers, `overflow`, `underflow`, `rd_data` |
| `wclk`, `rclk` | in | Write / read clocks |
| `wr_en`, `wr_data[7:0]` | in | Write request and data |
| `rd_en` | in | Read request |
| `full` | out | Pointer indices equal, MSBs differ |
| `empty` | out | Read and write pointers equal |
| `overflow` | out | Registered: write attempted while `full` |
| `underflow` | out | Registered: read attempted while `empty` |
| `rd_data[7:0]` | out | Registered read data |

`full` and `empty` are combinational from the pointers. Writes and reads are ignored when full / empty and raise `overflow` / `underflow` one clock later.

---

## Repository layout

```
.
├── README.md
├── docs/                 Published coverage report (URG HTML)
├── sim/                  Makefile (VCS and Questa flows)
├── rtl/                  DUT and interfaces
├── rst_agt_top/          Reset agent
├── wr_agt_top/           Write agent
├── rd_agt_top/           Read agent
├── tb/                   Environment, scoreboard, virtual sequencer/sequences, top
└── test/                 Package and tests
```

### `rtl/`

| File | Purpose |
|---|---|
| `fifo.v` | Asynchronous FIFO (16 x 8) with full / empty / overflow / underflow flags. |
| `wr_if.sv` | Write interface on `wclk`: `wr_data`, `wr_en`, `full`, `overflow`; `drv_cb` / `mon_cb` clocking blocks; `DRV` / `MON` modports. |
| `rd_if.sv` | Read interface on `rclk`: `rd_en`, `rd_data`, `empty`, `underflow`; same clocking block / modport structure. Contains assertions `a_overflow` (underflow flag equals the registered `rd_en && empty`) and `a_flag_rst` (during reset, `!underflow && empty`), and cover properties `c_underflow`, `c_empty`. |
| `rst_if.sv` | Reset interface (no clock) with `apply_reset(hold)` task that asserts reset, waits `hold`, then deasserts. |

### `rst_agt_top/` – reset agent

| File | Purpose |
|---|---|
| `rst_agt_config.sv` | Virtual `rst_if`, `is_active`, static counters `rst_mon_data` / `rst_drv_data`. |
| `rst_xtn.sv` | Item: `hold` (10..50), `gap` (0..500), `rst_assert` (set by the monitor). |
| `rst_seqs.sv` | Sequence with `hold` / `gap` knobs (default 20 / 0) that sends one reset item. |
| `rst_driver.sv` | Applies an initial reset, then per item waits `gap` and pulses reset for `hold`. |
| `rst_monitor.sv` | Detects reset assert / release edges and publishes them on its analysis port. |
| `rst_agt.sv` | Agent: monitor always; driver and sequencer when active. |

### `wr_agt_top/` – write agent

| File | Purpose |
|---|---|
| `wr_agt_config.sv` | Virtual `wr_if`, `is_active`, counters `wr_mon_data` / `wr_drv_data`. |
| `wr_xtn.sv` | Parameterized item: random `wr_data` and `wr_en` (70% high); `full` and `overflow` sampled by the monitor. |
| `wr_seqs.sv` | Sequence that sends `n` items with `wr_en` forced to `en`. |
| `wr_driver.sv` | Drives `wr_en` / `wr_data` through `drv_cb`, one item per `wclk` cycle, idle between items. |
| `wr_monitor.sv` | Samples `wr_en`, `wr_data`, `full`, `overflow` every `wclk` cycle and publishes them. |
| `wr_agt.sv` | Agent: monitor always; driver and sequencer when active. |

### `rd_agt_top/` – read agent

| File | Purpose |
|---|---|
| `rd_agt_config.sv` | Virtual `rd_if`, `is_active`, counters `rd_mon_data` / `rd_drv_data`. |
| `rd_xtn.sv` | Parameterized item: random `rd_en` (70% high); `rd_data`, `empty`, `underflow` sampled by the monitor. |
| `rd_seqs.sv` | Sequence that sends `n` items with `rd_en` forced to `en`. |
| `rd_driver.sv` | Drives `rd_en` through `drv_cb`, one item per `rclk` cycle, idle between items. |
| `rd_monitor.sv` | Samples `rd_en`, `rd_data`, `empty`, `underflow` every `rclk` cycle and publishes them. |
| `rd_agt.sv` | Agent: monitor always; driver and sequencer when active. |

### `tb/`

| File | Purpose |
|---|---|
| `env_config.sv` | Env-level config: `has_*` flags (reset / write / read agents, scoreboard, virtual sequencer) and the three agent configs. |
| `env.sv` | Builds the enabled agents, scoreboard and virtual sequencer; connects the three monitors to the scoreboard and the agent sequencers to the virtual sequencer. |
| `fifo_scoreboard.sv` | Parameterized scoreboard (`DATA_WIDTH=8`, `MEM_DEPTH=16`) with a queue-based reference model, flag checks and three covergroups (see below). |
| `virtual_sequencer.sv` | Holds handles to the write, read and reset sequencers. |
| `virtual_sequence.sv` | Base `virtual_sequence` with helpers `do_reset`, `do_write`, `do_read`, plus the three scenario sequences below. |
| `tb_top.sv` | Top module: `wclk` (10-unit period) and `rclk` (14-unit period), interfaces, DUT, `uvm_config_db` setup, `run_test()` (test chosen with `+UVM_TESTNAME`). |

### `test/`

| File | Purpose |
|---|---|
| `fifo_pkg.sv` | Package including all classes in dependency order; defines `write_xtn`, `read_xtn` and `scoreboard` typedefs. |
| `test_lib.sv` | `base_test` plus the three tests below. |

### `docs/`

URG HTML coverage report (`index.html` entry page, `urgReport/` with dashboard, tests, covergroups, assertions and hierarchy pages).

### `sim/`

`Makefile` with VCS (default) and Questa targets for compile, run, waveform, regression and coverage report.

---

## Testbench architecture

```
                              tb_top
        ┌──────────────────────────────────────────┐
        │ rst_if      wr_if (wclk)      rd_if (rclk)│──── fifo (DUT)
        └──────────────────────────────────────────┘
                              │  config_db (virtual interfaces)
                              ▼
                  test ── env_config ──► env
                                          ├── reset_agt : sequencer → driver, monitor ─┐
                                          ├── write_agt : sequencer → driver, monitor ─┼─► fifo_scoreboard
                                          ├── read_agt  : sequencer → driver, monitor ─┘   (ref model + coverage)
                                          └── v_seqrh   : virtual sequencer → 3 agent sequencers
```

Configuration flow: `tb_top` sets the virtual interfaces → the test gets them and fills the agent configs inside `env_config` → `env` sets each agent config in `uvm_config_db` → agents, drivers and monitors read them in `build_phase`.

### Scoreboard

- Keeps a queue (`ref_model`) of expected data: pushed on an accepted write (`wr_en && !full`), popped on an accepted read (`rd_en && !empty`).
- Checks read data against the popped value (`data_pass` / `data_fail`).
- Checks `overflow`, `underflow`, `full` and `empty` against the model (`flag_fail`).
- During reset checks that `full`, `overflow` and `underflow` are low and `empty` is high (`rst_pass` / `rst_fail`), and clears the model when reset asserts.
- Prints a pass/fail summary and the coverage of each covergroup in `report_phase`.

| Covergroup | Coverpoints | Crosses |
|---|---|---|
| `cg_wr` | occupancy (empty / quarter / almost / full), `wr_en`, `full`, `overflow`, `wr_data` ranges | `wr_en` x `full`, `wr_en` x occupancy |
| `cg_rd` | occupancy, `rd_en`, `empty`, `underflow`, `rd_data` ranges | `rd_en` x `empty`, `rd_en` x occupancy |
| `cg_rst` | occupancy when reset hits (empty / partial / full) | none |

---

## Tests

All tests extend `base_test`, which starts a virtual sequence on the virtual sequencer and drops the objection 100 time units later.

| Test | Virtual sequence | Scenario |
|---|---|---|
| `fill_drain_test` | `fill_drain_sequence` | Reset, write 20 words (overfills the 16-deep FIFO, exercising `full` / `overflow`), then read 30 (drains it, exercising `empty` / `underflow`). |
| `simult_rw_test` | `simult_rw_sequence` | Reset, write 8, then 40 writes and 40 reads in parallel. |
| `mid_reset_test` | `mid_reset_sequence` | Reset, write 8, reset mid-traffic, write 20, reset again. |

---

## Running

Run everything from `sim/`.

```
make help          # list targets
make run_test      # fill_drain_test      -> coverage in mem_cov1.vdb / urgReport1
make run_test1     # simult_rw_test       -> coverage in mem_cov2.vdb / urgReport2
make run_test2     # mid_reset_test       -> coverage in mem_cov3.vdb / urgReport3
make regress       # clean, compile, run all three, merge coverage into urgReport
make cov           # open the merged coverage database in Verdi
make view_wave1    # view waveform of test 1 (view_wave2, view_wave3 for the others)
make clean
```

- The simulator is chosen at the top of the Makefile (`SIMULATOR = VCS` by default, `Questa` also supported). Set `FSDB_PATH` to your local Verdi install for the VCS flow.
- To run a single test by hand after compiling, pass `+UVM_TESTNAME=<test>`, e.g. `./simv +UVM_TESTNAME=mid_reset_test`.
- Add `+UVM_VERBOSITY=UVM_MEDIUM` to see per-transaction driver and monitor prints.

---

## Coverage Report

- Live report: https://josejosephmanoor.github.io/FIFO_UVM/
- Source files: [`docs/index.html`](docs/index.html) (entry page) and [`docs/urgReport/`](docs/urgReport/)

The report is the merged result of `fill_drain_test`, `simult_rw_test` and `mid_reset_test`, generated with `make regress` (URG).

## Notes

- Agent counters in the config classes are `static`, so they are shared across all instances of that config type.
- The write and read monitors publish a transaction on every clock edge, including idle cycles.
