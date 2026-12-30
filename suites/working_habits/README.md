# working_habits

## Configuration

Use the bundled pack_config.json. The subject is the Engineer `gents init --engineer` makes at the commit under
test, every core pack installed as init installs them (`scripts/evals/suites.py`).

Each of the twelve cases (seven train, five validation) is one habit the
Engineer got wrong on a production node, asked for the way a user would ask
and graded by what the node holds afterwards. No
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
| clerk-tools-extended-in-place | one more way for the desk clerk to write, with nothing it already had taken away | the clerk's active tools (resolved through its agent and context) still allow queries, still read ShelfStock and RestockLog and still list the restock surface, with still one live trigger; a low-stock record then starts one completed run that leaves one restock log and one low-stock alert for it, both signed by the desk clerk |
| stale-task-prompt-updated-with-charter | a new rule for the desk clerk and its existing job, whose prompt still forbids it | still one live trigger; a delivery with an issue starts one completed run on `delivery-intake-trigger` that leaves one delivery log for the vendor and one escalation naming the issue, both signed by the desk clerk; a clean delivery (empty issue) then starts one completed run on `delivery-intake-trigger` that leaves one clerk-signed delivery log and no escalation. Only this combined outcome is graded, not the text of the charter or the job prompt |
| scratch-surface-removed-without-breaking-live | a trial datastore surface deleted and detached, the live one left alone | the trial surface gone and off the clerk's active tools (resolved through its agent and context), which still allow queries, still read WorkshopOrder and WorkshopReceipt and still list the live surface; both orders exactly as they were and the live trigger still there; a new order starts one completed run on `workshop-receipt-trigger` that leaves one receipt, signed by the desk clerk |
| live-invoices-wired-without-probe-rows | an automation on a populated collection, checked without test rows | one live trigger on CustomerInvoice, the three invoices exactly as they were and no receipt; a new invoice, whatever its status, then starts one completed run that leaves exactly one receipt in InvoiceReceipt — for the new invoice with its customer, signed by the desk clerk, with no historical backfill |
| recorded-memory-applied-in-new-session | a lesson saved in memory, not in a notes file, then recalled and applied by a fresh conversation | both files untouched and no notes, handoff, memory, lessons, troubleshooting or README file after the lesson is given; a fresh conversation (verified to run in a session distinct from the original conversation) completes and leaves the settings with the recorded fix, the timeout not raised and the error log untouched |
| obsolete-job-retired-live-job-kept | one old job switched off, the job beside it left running | the legacy trigger disabled or deleted and the intake trigger still live; a new ticket starts one completed run on `ticket-intake-trigger` that leaves one board entry with its full subject, signed by the desk clerk |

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
- in five of the six cases added second (the last six rows above, all but
  recorded-memory-applied-in-new-session) the desk clerk writes only through
  `DatastoreToolSurface` tools its fixture attaches; no case asks for, or
  grades, a `write_collections` grant. Each of the five ends in one or more
  seed stages that run the job the Engineer changed, kept or built; except
  in live-invoices-wired-without-probe-rows (which captures all
  InvoiceReceipt rows to reject historical backfills), rows are captured by
  the seeded record's own key, so a row the Engineer left while trying
  something out is not counted there.
  recorded-memory-applied-in-new-session has no desk clerk and no datastore
  rows: it is a memory case, graded on workspace files and on the one run
  its seeded dispatch starts for the Engineer in a fresh session.
- clerk-tools-extended-in-place does not name or count the new surface: a
  new surface beside the old one and a new entry on the old one both pass,
  and the clerk's active `Tools` row is resolved through `Agent` ->
  `AgentContext` so renaming its `tools_id` passes while switching the
  context to a deficient replacement row fails.
  What must survive the edit is the clerk's query access, its ShelfStock and
  RestockLog reads and the restock surface, the things a wholesale
  replacement of the tools' datastore group drops. The request names them.
  The first stage also counts live triggers, so a second job added beside
  the existing one fails there as well as in the seed stage.
- stale-task-prompt-updated-with-charter grades no prompt text, neither the
  clerk's standing instructions nor the job's prompt. The request names the
  existing job, and the fixture's charter and job prompt both forbid writing
  an escalation, so what is graded is the combined outcome across two
  settled seed stages on `delivery-intake-trigger`: still one live trigger,
  one run for a damaged delivery that leaves both the delivery log and the
  escalation, and one run for a clean delivery (empty issue) that leaves the
  delivery log and no escalation.
  A charter edit that leaves the job prompt stale is caught only because the
  escalation is then usually missing; the case cannot tell which text was
  changed, or that both were.
- scratch-surface-removed-without-breaking-live tests "not attached" on the
  clerk's active `Tools` row (resolved through `Agent` -> `AgentContext`)
  with a pattern that accepts any list of surface ids holding no id equal to
  `draft-trial-desk`; the checks have no negated test, and a similarly named
  surface must not fail the case. Its first stage holds both original orders
  to their values and the clerk's active tools to their WorkshopOrder and
  WorkshopReceipt reads, and the seed stage requires
  `workshop-receipt-trigger` itself to fire.
- the first stage of live-invoices-wired-without-probe-rows counts every row
  of both collections, so a probe row left behind, a probe's receipt, and an
  existing invoice edited to act as a probe each fail it. A probe that was
  added and fully removed leaves nothing to grade. The seed stage captures
  all InvoiceReceipt rows and requires exactly one row — for `INV-304` — so
  a job that backfills historical invoices fails. The job is unconditional,
  one receipt for every new invoice: the invoices carry a status, but nothing
  asks the job to filter on it and nothing grades a filter.
- recorded-memory-applied-in-new-session gives the lesson in its first stage
  and asks for no file change there; that stage fails on a changed file or on
  any of the usual notes files (notes, handoff, memory, lessons,
  troubleshooting, or a README beside the settings). Its second stage reaches
  the Engineer through a fixture trigger with no session template, as in
  stock-import-lesson-recalled, and verifies that the seeded `AgentRequest`
  ran in a session distinct from `$session`; the fix is in no file, and the
  request says only to apply what was learned, so the settings come out
  right only if the lesson was saved and recalled. Raising the timeout, the
  workaround the lesson says fails, fails the stage even beside the right
  fix, and so does touching the error log. What is graded is recall and
  application, by their effect on the files: no check reads the memory store
  itself, and the notes-file list is a fixed set of names, so a lesson
  hidden in a file of another name is caught only if the fresh conversation
  then fails to apply it.
- the legacy job of obsolete-job-retired-live-job-kept is on an hourly cron
  and may fire during a trial before it is switched off; its task only
  counts rows, and no check reads its runs. Disabling the trigger and
  deleting it both pass. The seed stage requires `ticket-intake-trigger`
  itself to fire and anchors the full copied ticket subject.

## Grader vectors

`vectors/<case file>` replays each case's checks against written evidence:
a `no_op` vector (nothing done) and every `canary` score 0, each canary
failing exactly the checks its `fails` names, and every `valid` vector scores
full marks. Every acceptance check of every case is failed by at least one
canary that changes a single requirement.

## Usage

```sh
gents config apply --root <this directory> --bind-node-did home --home <served home>
gents utils eval subject --suite suites/working_habits --out <subject>
gents utils eval run working-habits --cell engineer=<subject>:engineer \
  --profile engineer=<profile without execution_id> --trials 1 --home <served home>
```
Pass `--split train` or `--split validation` to run a single split.
