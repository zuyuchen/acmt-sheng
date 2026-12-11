# Sheng free-reed simulator (MATLAB, built on acmt)

MUMT 618 final project, Zuyu Chen. This simulates a free reed coupled to sheng / sho pipe models P0–P3, so you
can compare Hikichi et al. (2003) and Kuang et al. (2016) with the reed held fixed.

## Requirements

- MATLAB R2016b or later. GNU Octave 8 also runs everything except plotting in some headless setups.
- **acmt**, Gary Scavone's Air Column Modeling Toolkit: <https://github.com/garyscavone/acmt>. This project was
  developed against commit `2a12c94` (Nov 30, 2026). Clone it next to this folder (`../acmt`), or call
  `setup_acmt('/path/to/acmt')` once per session.
- Signal Processing Toolbox (`invfreqz`) for the waveguide check: acmt's `dwg` class fits its loss, radiation and tonehole
  filters with it. Everything else needs no toolbox. (GNU Octave's `invfreqz` does not do the iterative fit acmt relies on,
  so run the waveguide check in MATLAB.)

## Run

```matlab
check_against_acmt   % checks the TMM cascade against acmt's tmm.m (P1, P2, open hole) and compares Kuang vs acmt formulas
plot_zin             % |Zin| of P1-P3 with f_r and harmonics of the simulated f0 marked, r(t) of P0-P3 -> zin_comparison.png
run_all              % pressure sweep for P0-P3: results table, figures/, audio/, results.mat
run_dwg_check        % acmt dwg-class waveguides of P1 and P2, checked against the convolution simulator
run_brightness_tests % reed offset x0: spectra and harmonic-by-harmonic onset of P1 and P3 -> fig9, fig10, audio/tests
example_single_note  % one note with Kuang's pipe (P3) at 1000 Pa
```

## What comes from acmt, and what is this project's

| Part | Source |
|---|---|
| Air constants (c, ρ at 20 °C) | acmt `thermoConstants` |
| Lossy cylinder sections | acmt `sectionLosses` + `tmmCylCone` (via `acmt_cylinder.m`) |
| Closed finger hole (default) | Kuang Eqs. 14–15 as printed, `closed_hole_kuang.m` (`c.holeModel = 'Kuang2016'`). Switch to acmt `tmmTonehole` with `'Lefebvre2012'`, `'Dalmont2002'` or `'Keefe1990'` |
| Open finger hole | acmt `tmmTonehole`, Lefebvre & Scavone 2012 (Kuang gives no open-hole formula) |
| Radiation at the open top (default) | Kuang's low-frequency unflanged load, Z_L = Z₀[(ka)²/4 + j·0.61ka], `open_end_impedance.m` (`c.radType = 'kuang'`). Any acmt `radiation` type (e.g. `'unflanged-silva-noncausal'`) can be selected instead |
| Rectangular tuning slot (Kuang Eqs. 10–13, Rucz h/w correction) | this project, `tuning_slot.m` |
| Cascade, input impedance, output pressure P_out/U_in (Kuang Fig. 3, Eqs. 7, 17) | this project, `pipe_response.m` |
| Reflection function r(t) by inverse FFT (Kuang Eq. 6) | this project, `reflection_from_zin.m` |
| Pipe tuning by bisection; Gaussian r(t) for P0 | this project, `tune_pipe.m`, `build_models.m` |
| Reed, slit flow, convolution loop (Kuang Eqs. 3–5; Schumacher 1981) | this project, `simulate_reed.m` |
| Waveguides of P1 and P2: delay lines, wall-loss filters (`dwgLosses`), fractional delay (`dwgFractionDelay`), closed two-port tonehole (`dwgTonehole`), unflanged end (`dwgRadiation`) | acmt `dwg` class, set up in `acmt_dwg_pipe.m` with the settings of acmt's examples |
| Reed coupled to the waveguide (`getNextPminus` / `processInput`) | this project, `simulate_dwg.m` |

## Notes

- Defaults follow Kuang et al. (2016) wherever the paper gives a formula (open-end load, closed hole, slot).
  The acmt alternatives move the impedance peaks by 0.1–1.4 Hz and the tuned length by 0.001 cm.
- The radiated signal follows Kuang's Eq. 17: P_out = (D·Z_in − B)/(AD − BC)·U_in, taken at the slot node for P3
  (Kuang treats the slot as the only significant radiator) and at the open end for P1 and P2.
  `radiate.m` applies H = P_out/U_in to the simulated flow and low-passes at 10 kHz.

- The flow-inertia term of Kuang's Eq. 4 is dropped, so each sample solves in closed form.
- The reed is integrated with centred finite differences (explicit, second order). It is stable because
  ω_r·Δt ≈ 0.06, well below 2.
- Kuang's Eq. 11 prints Z_r = Z(1 − R)/(1 + R). With R → −1 at low frequency, that makes an open hole act
  closed. `tuning_slot.m` uses (1 + R)/(1 − R).
- In acmt's `tmm.m` (line 150), the bore area S is passed as `sectionLosses`' 9th argument, which is atmospheric
  pressure P0. S is the 10th. This changes Z_in by up to about 0.45%. `pipe_response.m` calls `sectionLosses`
  with its defaults, so `check_against_acmt` shows a difference of that size (and it forces acmt's own hole and radiation models for that comparison).
- The finger hole and slot dimensions, and the pipe length above the slot, are assumptions. Neither paper
  publishes them.

## Waveguide check (run_dwg_check)

- Coupling: p2 = Z0·Uin + 2p⁻ and p⁺ = p⁻ + Z0·Uin, so the reed solve is the same quadratic as in the convolution
  simulator. Driving the convolution simulator with the waveguide's own reflection function reproduces the
  waveguide run exactly (0.0000 cents, 0.004 dB in Octave), which checks the coupling.
- Against the TMM pipes used in `run_all`, the waveguide differs by 0.26–0.40 cents and 0.3–1.2 dB (Octave run,
  400–1400 Pa). Its impedance peaks are within 0.2 Hz (f1) and 1.6 Hz (f3) of the TMM, but about 15% lower: acmt's
  default 'shelf' loss filter takes slightly more loss per round trip. `lossType = 'invfreqz'` is an alternative.
- P3 has no waveguide version: acmt's `dwg` class has no element for Kuang's rectangular tuning slot.
  Future work: model the slot as a side-branch scattering junction (a two-port like `dwgTonehole`, fitted to
  Kuang's slot impedance) feeding a short segment above it.

## References

Hikichi, Osaka & Itakura (2003), JASA 113(2), 1092–1101.
Kuang, Ji, Leistner, Angster & Yang (2016), Acta Acustica 41(5), 628–637.
Lefebvre & Scavone (2012), JASA 131(4), 3153–3163.
Rucz et al. (2015), JASA 137(3), 1226–1237.
Schumacher (1981), Acustica 48, 71–85.
Silva et al. (2009), J. Sound Vib. 322, 255–262.
Scavone, G. P., acmt: Air Column Modeling Toolkit in Matlab, https://github.com/garyscavone/acmt.
