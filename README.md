# SWYNEX Task 3: Simulate testbench (Digital controller, simulated)

VLSI Design Internship, Curriculum V2, Task 03.
All data here is synthetic or supplied practice data for a fictional case. There are no passwords, keys or personal data in this repository.

## Overview
A self-checking Verilog testbench (`tb/tb_controller.v`) simulates the 16 cases in `practice-data.csv` against a small controller design (`rtl/controller.v`) and compares the observed output with the expected output. Extra synthetic cases test a missing input and a constraint violation.

## Tools
- Icarus Verilog (iverilog, vvp): compile and simulate
- GTKWave: waveform viewing
- Python 3: converts CSV to a vector file
- VS Code: editing

## Folder structure
| Folder or file | Purpose |
|---|---|
| `rtl/controller.v` | Design under test |
| `tb/tb_controller.v` | Testbench (main deliverable) |
| `scripts/csv_to_vec.py` | Converts CSV to a `.mem` vector file and checks values |
| `input/` | Original supplied CSVs plus my synthetic CSVs |
| `vectors/` | Generated `.mem` files |
| `logs/` | Simulation logs (evidence) |
| `results/` | Waveform `.vcd` files and screenshots |
| `validation.csv` | Validation cases: expected, observed, evidence |

## Workflow (original to output)
```
input/practice-data.csv
  -> scripts/csv_to_vec.py
  -> vectors/practice.mem
  -> tb/tb_controller.v + rtl/controller.v (vvp)
  -> logs/practice.sim.log and results/practice.vcd
  -> validation.csv
```

## How to reproduce (Windows PowerShell, run from the project root)
```
iverilog -g2005-sv -o results/sim.vvp rtl/controller.v tb/tb_controller.v

python scripts/csv_to_vec.py input/practice-data.csv vectors/practice.mem
vvp results/sim.vvp +VEC=vectors/practice.mem +N=16 +TAG=practice | Out-File -Encoding utf8 logs/practice.sim.log

python scripts/csv_to_vec.py input/synthetic-missing.csv vectors/missing.mem
vvp results/sim.vvp +VEC=vectors/missing.mem +N=2 +TAG=missing | Out-File -Encoding utf8 logs/missing.sim.log

python scripts/csv_to_vec.py input/synthetic-violation.csv vectors/violation.mem
```
Waveform: `gtkwave results/practice.vcd`

## Input fields (from data-dictionary.csv)
`case_id` (text identifier), `reset`, `enable`, `input_a`, `input_b` (1-bit logic inputs, 0 or 1), `expected_output` (1-bit expected result). There are no physical units because these are logic levels.

## Assumptions and decisions
1. No design code was supplied, so the behaviour was inferred from the 16 records: `out = ~reset & enable & input_a & input_b`. Reset has priority over everything, and the output is 1 only for case T08.
2. The design is purely combinational. The testbench waits 5 ns after applying each vector before comparing.
3. The testbench uses `===` and `!==`, so unknown values (`x`) are never silently treated as 0 or 1.
4. Constraint: every field must be 0 or 1. An empty value is **not** replaced with 0; it becomes `x`. Any other value (for example 2) is rejected by the converter with exit code 2.
5. In `synthetic-missing.csv`, an empty `expected_output` means the expected result is undefined (`x`).
6. The output of the preceding task was not available, so a small baseline was reconstructed from the supplied practice data, as the learning guide allows.

## Validation results
| Test | Case | Result |
|---|---|---|
| T01 | Normal: 16 practice vectors | 16 of 16 PASS |
| T02 | Missing input: `input_b` empty | PASS: `x` propagated when the output depends on the missing value, and 0 when `input_a=0` |
| T03 | Constraint violation: `input_b=2` | PASS: rejected with exit code 2, simulation not run |

Full details and evidence paths are in `validation.csv`. Evidence files: `logs/practice.sim.log`, `logs/missing.sim.log`, `results/practice_waveform.png`, `results/violation_terminal.png`.

## Synthetic data
`input/synthetic-missing.csv` and `input/synthetic-violation.csv` were created by me for testing. They are synthetic and contain no real data.

## Limitations
- The behaviour is inferred from only 16 vectors. It covers every combination of the four inputs but says nothing about timing or clocked behaviour.
- The design is combinational only. There is no clock, no gate-level simulation and no timing analysis.
- Missing-input results reflect Verilog 4-state logic (`x`), not real silicon behaviour.
- Only Icarus Verilog was used.