# Sheng free-reed simulator (MATLAB, built on acmt)

MUMT 618 final project, Zuyu Chen. This simulates a free reed coupled to sheng / sho pipe models P0–P3, so you
can compare Hikichi et al. (2003) and Kuang et al. (2016) with the reed held fixed.

## Requirements

- MATLAB R2016b or later. GNU Octave 8 also runs everything except plotting in some headless setups.
- **acmt**, Gary Scavone's Air Column Modeling Toolkit: <https://github.com/garyscavone/acmt>. This project was
  developed against commit `2a12c94` (Nov 30, 2026). Clone it next to this folder (`../acmt`), or call
  `setup_acmt('/path/to/acmt')` once per session.
- No toolboxes. The waveguide part is this project's own code and doesn't use acmt's `dwg` class or `invfreqz`.

## Run

```matlab
check_against_acmt   % checks this project's TMM cascade against acmt's tmm.m (P1, P2) and the open-hole case
plot_zin             % input impedance of P1-P3 and r(t) of P0-P3 -> zin_comparison.png
run_all              % pressure sweep for P0-P3: results table, figures/, audio/, results.mat
run_dwg_check        % waveguide version of P1, checked against the convolution simulator
example_single_note  % one note with Kuang's pipe (P3) at 1000 Pa
```

## What comes from acmt, and what is this project's

| Part | Source |
|---|---|
| Air constants (c, ρ at 20 °C) | acmt `thermoConstants` |
| Lossy cylinder sections | acmt `sectionLosses` + `tmmCylCone` (via `acmt_cylinder.m`) |
| Closed / open finger hole | acmt `tmmTonehole`, Lefebvre & Scavone 2012 (via `acmt_hole.m`). `closed_hole_kuang.m` is Kuang's Eqs. 14–15 as printed, selectable with `c.holeModel = 'Kuang2016'` |
| Radiation at the open top | acmt `radiation`, `'unflanged-silva-noncausal'` |
| Rectangular tuning slot (Kuang Eqs. 10–13, Rucz h/w correction) | this project, `tuning_slot.m` |
| Cascade, input impedance, slot output transfer function (Kuang Fig. 3, Eqs. 7, 17) | this project, `pipe_response.m` |
| Reflection function r(t) by inverse FFT (Kuang Eq. 6) | this project, `reflection_from_zin.m` |
| Pipe tuning by bisection; Gaussian r(t) for P0 | this project, `tune_pipe.m`, `build_models.m` |
| Reed, slit flow, convolution loop (Kuang Eqs. 3–5; Schumacher 1981) | this project, `simulate_reed.m` |
| Waveguide P1: delay line + fitted biquad | this project, `dwg_design.m`, `simulate_dwg.m` |

## Notes

- The flow-inertia term of Kuang's Eq. 4 is dropped, so each sample solves in closed form.
- The reed is integrated with centred finite differences (explicit, second order). It is stable because
  ω_r·Δt ≈ 0.06, well below 2.
- Kuang's Eq. 11 prints Z_r = Z(1 − R)/(1 + R). With R → −1 at low frequency, that makes an open hole act
  closed. `tuning_slot.m` uses (1 + R)/(1 − R).
- In acmt's `tmm.m` (line 150), the bore area S is passed as `sectionLosses`' 9th argument, which is atmospheric
  pressure P0. S is the 10th. This changes Z_in by up to about 0.45%. `pipe_response.m` calls `sectionLosses`
  with its defaults, so `check_against_acmt` shows a difference of that size.
- The finger hole and slot dimensions, and the pipe length above the slot, are assumptions. Neither paper
  publishes them.

## References

Hikichi, Osaka & Itakura (2003), JASA 113(2), 1092–1101.
Kuang, Ji, Leistner, Angster & Yang (2016), Acta Acustica 41(5), 628–637.
Lefebvre & Scavone (2012), JASA 131(4), 3153–3163.
Rucz et al. (2015), JASA 137(3), 1226–1237.
Schumacher (1981), Acustica 48, 71–85.
Silva et al. (2009), J. Sound Vib. 322, 255–262.
Scavone, G. P., acmt: Air Column Modeling Toolkit in Matlab, https://github.com/garyscavone/acmt.
