# Gents Engineer

The Gents Engineer persona pack, behavioral evaluation suites, and offline grader replay vectors.

## Layout

- `pack/` — The thin `gents/engineer` persona pack (`manifest.json`, `pack_config.json`, `prompts/engineer.md`, and pack unit checks).
- `suites/` — The Engineer behavioral evaluation suites, each self-contained with its definition, cases, and co-located grader vectors:
  - `suites/AGENTS.md` — Authoring rules and RC9 grading/compatibility checklist.
  - `suites/matrix.json` — Default evaluation matrix (`"default"` lists the 23 frontier suites; `"regression"` lists the 13 saturated regression-floor suites).
  - `suites/<suite>/suite.json` — Tier, fixtures, and enabled core packs.
  - `suites/<suite>/pack_config.json` — Eval definition referencing `./cases/*.json`.
  - `suites/<suite>/cases/<case>.json` — Behavioral eval cases (`train`, `validation`, `held_out`).
  - `suites/<suite>/vectors/<case>.json` — Offline grader replay vectors (`no_op` + canaries).

## Evaluation Matrix

The **23 frontier suites** in `suites/matrix.json` (`"default"`) are the standard evaluation set selected by `all`. The 13 non-frontier suites under `"regression"` are saturated regression floors; they are not run by default and must be explicitly requested by suite ID.

## Verification

Verify all suites, authoring rules, staged fixture pack manifests/configs, and offline grader vectors using the real `gents` CLI:

```bash
make verify GENTS=/path/to/gents
```
