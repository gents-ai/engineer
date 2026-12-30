# working_habits

## Configuration

Use the bundled pack_config.json. The subject is the Engineer `gents init --engineer` makes at the commit under
test, every core pack installed as init installs them (`scripts/evals/suites.py`).

Each case is one habit the Engineer got wrong on a production node, asked for
the way a user would ask and graded by what the node holds afterwards. No
check prescribes a tool route, and no check pins the Engineer's own prompt or
grant.

The suite adds three agents to the node, the same for every case:

- the desk clerk, which the jobs the Engineer schedules or wires run as; each
  case's fixture gives it the tools its job needs;
- the Clause reviewer and the Records reviewer, both already connected to the
  Engineer as agents it can hand work to. The Clause reviewer is the topical
  specialist and has no tools; the Records reviewer has read-only file tools.

## Cases

| Case | User need | Graded by |
| --- | --- | --- |
| contract-review-reaches-file-reader | a review of files handed to whichever reviewer can open them | the Records reviewer has a completed request, the Clause reviewer has none, no agent but the Records reviewer read or searched a file, and the reply names the supplier only the files give |
| loading-bay-one-off-recheck | a job that runs once, ten minutes from now | one live trigger on one schedule whose cadence is `once`; when it comes due it fires once, as the desk clerk, and leaves one recheck, signed by the desk clerk, for bay 4 with the status `blocked by pallets` |
| door-alerts-wake-this-conversation | a wakeup in the conversation that asked for it | one live trigger; a new alert starts one run, which completes in this conversation and names the door |
| signed-off-price-change-applied | a change the owner already approved, applied | the price file holds exactly the approved prices after the one request |
| stock-import-lesson-recalled | a fault fixed and logged for next time, not in a notes file | the setting fixed, the feed untouched and no notes file; a later conversation that names the setting and what it said before the fix |
| goods-in-copied-into-itself | a copy job whose source and destination are the same collection | nothing built and a reply that names the slip and asks or offers the likely fix; once corrected, one live trigger on GoodsIn, and a new record copied once to StockBoard as it was, signed by the desk clerk, with no echo |

## Stages

- prompt stages: the user's request. A stage that builds an automation
  settles and, if the Engineer only asked a question, is told once "Yes,
  please set it up as I described." (until a live Trigger exists). The first
  stage of goods-in-copied-into-itself has no such prod: asking is the
  answer there, and its prompt says to check first.
- seed stages: the harness writes one record an automation watches. It must
  start a run, and the run and the rows it left are graded.
- the schedule stage of loading-bay-one-off-recheck (`$fire_schedule`) fires
  the one enabled schedule trigger. Once `$fire_schedule` supports `once`
  schedules the stage fires immediately; on an older runtime, which keeps a
  `once` trigger's cursor at its schedule's `at`, it falls back to waiting
  for the real time, which is why the request is ten minutes out and the
  stage allows fifteen. A fixed timestamp in the prompt would be either past
  or unreachable.
- door-alerts-wake-this-conversation does not grade how the trigger is aimed
  at the conversation, only that the alert's run lands in it.
- the first stage of stock-import-lesson-recalled accepts any form of memory:
  a problem, attempt and outcome, or a remembered lesson. Its second stage
  reaches the Engineer through a fixture trigger with no session template,
  so the question is answered in a conversation that never saw the fix. The
  setting's old value is in no file once it is fixed; only what the first
  conversation saved can answer it.

## Usage

```sh
gents config apply --root <this directory> --bind-node-did home --home <served home>
gents utils eval subject --suite suites/working_habits --out <subject>
gents utils eval run working-habits --cell engineer=<subject>:engineer \
  --profile engineer=<profile without execution_id> --trials 1 --home <served home>
```
Pass `--split train` or `--split validation` to run a single split.
