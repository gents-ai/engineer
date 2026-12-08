# Gents Engineer

The Gents Engineer persona pack, behavioral evaluation suites, and offline grader replay vectors.

## Layout

- `pack/` — The thin `gents/engineer` persona pack (`manifest.json`, `pack_config.json`, `prompts/engineer.md`, and pack unit checks).
- `suites/` — The Engineer behavioral evaluation suites, each self-contained with its definition, cases, and co-located grader vectors:
  - `suites/AGENTS.md` — Authoring and grading rules.
  - `suites/matrix.json` — Default evaluation matrix.
  - `suites/<suite>/suite.json` — Tier, fixtures, and enabled core packs.
  - `suites/<suite>/pack_config.json` — Eval definition referencing `./cases/*.json`.
  - `suites/<suite>/cases/<case>.json` — Behavioral eval cases (`train`, `validation`, `held_out`).
  - `suites/<suite>/vectors/<case>.json` — Offline grader replay vectors (`no_op` + canaries).

## Verification

Verify all suites, authoring rules, staged fixture pack manifests/configs, and offline grader vectors using the real `gents` CLI:

```bash
make verify GENTS=/path/to/gents
```
