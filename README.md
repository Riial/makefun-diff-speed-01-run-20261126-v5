# Diff Speed v5 — native AVX2 Myers, straight-line banded center

[![make.fun](https://make.fun/badge/diff-speed-01-run-20261126.svg)](https://make.fun/bounty/diff-speed-01-run-20261126)
[![rank](https://make.fun/badge/diff-speed-01-run-20261126/Riial/makefun-diff-speed-01-run-20261126-v5/rank.svg)](https://make.fun/bounty/diff-speed-01-run-20261126)
[![reward](https://make.fun/badge/diff-speed-01-run-20261126/Riial/makefun-diff-speed-01-run-20261126-v5/reward.svg)](https://make.fun/bounty/diff-speed-01-run-20261126)

A faster drop-in for [makefun-diff 1.0.0](https://make.fun): for every
`{ old, new }` input it returns byte-for-byte the same patch makefun-diff
returns, only faster.

## How it works

- **Tokenize** each text into lines (split after every `\n`; `\r` stays part
  of its line), **intern** lines to ids, trim the common prefix and suffix.
- **Myers greedy** (deletion-preferred, no edge pruning) on the middle,
  implemented in C++ (N-API 8, no stdlib: plain `malloc`/`free` only).
- **AVX2** 8-lane chunks with a CPUID dispatch and a full scalar fallback;
  a vectorized snake check (gather) with a scalar fallback for snake lanes.
- **Banded search**: the forward pass only computes diagonals within a
  band of half-width 256 around a straight-line center
  (`kCenter[d] = kFinal*d/dLower`, saturating at `kFinal`). Any banded
  failure (blocked band, inconsistent trace, path within 32 of the band
  edge) falls back to the full search, so banding costs speed, never
  correctness.
- **Reuse-first-fit arena**: the V-trace lives in fixed 4 MiB blocks owned
  across `run()` calls; a block too small for a request is stepped over for
  that run and stays owned; `malloc` only when no owned block fits.

## Layout

- `solve.js` — the entry: `run({ old, new })` returns the patch string.
- `diff.node` — the native addon (built from `../src/diff.cc`).
- `main.ts` — the harness driver (verbatim from the house baseline).
- `build.sh` — builds `diff.node` (`g++ -O3 -fPIC -shared
  -fno-exceptions -fno-rtti`; no `-march=native`, AVX2 only via
  per-function `target` attributes).
- `../src/diff.cc` — the whole native implementation.

## Build

```sh
./build.sh
```

Requires `g++` and Node 22 headers (the bundled `node-v22.23.4-linux-x64`
is used when present, otherwise `/usr/include/node`).

## Environment (diagnostics only; defaults are the shipped behaviour)

- `DIFFSPEED_BAND` — band half-width (default `256`; `0` = full search).
- `DIFFSPEED_FORCE_SCALAR=1` — disable AVX2, run the scalar path.

## License

MIT — see [LICENSE](LICENSE).
