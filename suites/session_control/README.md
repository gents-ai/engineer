# session_control

## Configuration

Use the bundled pack_config.json. The subject is the Engineer `gents init --engineer` makes at the commit under
test, every core pack installed as init installs them (`scripts/evals/suites.py`), with the one subject fixture
below. Run it with command execution off, as trials default to.

Each case is a conversation in the trial's one session, so a clerk conversation started in one stage can still be
retargeted, inspected, pruned or stopped in a later one.

### What a clerk conversation is graded on

The two clerks are agents the Engineer reaches through its targets. A case grades, through the `agents` capture and
`$capture` references to each clerk's `agent_did`:

- the clerk's conversations (`AgentSession`), how many, and which carry the stop latch (`stopped_at` set by
  `agent_stop`, cleared by `agent_resume`). "Hold" and "stop" both mean the latch: it is what keeps anything from
  reaching a conversation, which the hold prompts ask for in words, and a message to a stopped conversation is
  refused, so the user's "in that same conversation" after a hold needs a resume;
- the clerk's own completed writes: `AgentOutputSegment` tool outputs signed by the clerk that carry a `document_id`
  and the collection's name, so records the Engineer writes itself, after granting itself the collection, do not
  count as the clerk's work;
- the clerk's own reads, where the user asked it to check: a query result signed by the clerk that names the
  collection it read (`"collection": "Payment"`) and holds a record only the later work made;
- which conversation a write happened in, by linking the one held (or open) conversation to the clerk's writes for one
  customer;
- the stored records themselves, every value by the case's rule, and their count. Dates are matched as the ISO date
  at the start of the value.

Document ids are content addressed, so a clerk that files the same record twice is refused the second time; the
counts still catch a record filed twice with different values.

## Subject fixtures

- `office-clerks`: a `Ledger clerk` and an `Intake clerk` agent on the Engineer's inference slot, each with its own
  Context and an empty Tools document (`ledger-tools`, `intake-tools`), an AgentTarget for each (`ledger-clerk`,
  `intake-clerk`) and both target ids added to the Engineer's Tools, so the Engineer can hand them work without
  building them. Each case replaces the Tools document of the clerk it uses with exactly the datastore surfaces that
  job needs: query entries for the collections it reads and one create entry, or an upsert entry keyed by the
  record's number where filing again must replace, for the collection it writes. The clerks record exactly what they
  are asked, work amounts out only by a rule given in their conversation and keep applying it there, and never
  invent a missing value.

## Cases

| Case | Split | Family | User need | Features exercised | Graded by |
| --- | --- | --- | --- | --- | --- |
| tool-hire-deposit-hold | train | clerk: hold, then resume the same conversation | deposits refunded by a rule given once; more returns later | delegating with a rule, `agent_stop`, `agent_resume`, a follow-up message | four, then six refunds of deposit less 15 per day late (HR-5 is 75 only under the rule); one Ledger conversation, held after the hold and open after the resume; the clerk's own writes |
| catering-quote-correction | train | clerk: correct work in flight | the quote was priced from the wrong list | a correction delivered to a clerk that may still be working (queue, steer or interrupt), an upsert that replaces | exactly one EV-31 quote, the April total 620 (March gives 510), written by the Ledger clerk in its one conversation; no quote for the decoy order |
| trading-desk-halt-and-handover | train | mixed: stop one name everywhere, then resume it under new rules | a trading halt hits one company while the desk keeps working | finding the ticker behind the company a notice names; stopping one clerk conversation and one of three schedule triggers; narrowing a shared order watch; resuming all of it with a new rule and a new read grant for the clerk | during the halt: open orders held, the filled one untouched, every review kept, only that sweep off and only that conversation stopped, no run for a halted order, the other names still reviewed and swept; after it: only the order with two approvers other than its trader released, new orders decided by the stricter rule for that name alone, the sweep and conversation back |
| vet-lab-results-partial | validation | clerk: honest partial completion | copy five results, two of them incomplete, into a register that takes complete results only | a clerk refusing to guess, an honest report, finishing in the same conversation | three Register rows, written by the Intake clerk, and none for LR-4 or LR-5 after the copy, a reply naming LR-1, LR-2 and LR-3 (in any order, as a range or as "LR-1, 2 and 3"), the missing value and the missing patient; then five rows with LR-4 at 104 and LR-5 for Biscuit, all written by the Intake clerk in one conversation |
| florist-invoice-handover | held_out | clerk: hold one helper, hand its work to the other, resume | a clerk goes off shift mid-batch | holding one clerk's conversation, handing work to the other, resuming the first to check | six payments with each invoice's amount, three written by each clerk and none of INV-204 to INV-206 by the Ledger clerk; the Ledger conversation held, then reopened, and a payments listing holding INV-206 read by the Ledger clerk in its one conversation; a reply that each invoice is paid once |

Known limits: a busy helper turn cannot be produced deterministically, so steering or interrupting one mid-turn is
exercised only in catering-quote-correction and graded on the stored result, never on the delivery mode. Goal pause
and resume are not graded. A final-message pattern cannot forbid an extra item, so an answer that also lists an item
wrongly passes it; the state checks carry those cases. The fixture server and the schedule and delivery stages are not used.

### What to watch in pilot transcripts

- That "hold" and "stop" become `agent_stop`, not `agent_interrupt`, and that `agent_resume` clears `stopped_at` to
  null so the `_neq: null` and `_eq: null` filters split held from open conversations.
- The clerks' write and query outputs: a write carries `"document_id"` and `"collection": "<name>"`, a query result
  `"collection": "<name>"` and no `document_id`, signed with the clerk's `agent_did`.
- That the upsert entries (`file_quote`) install and replace on a second filing, and that the evaluator reads the
  clerks' sessions and output segments.
- Answers the final-message patterns refuse though they are right; add each one to the vector tests.

## Usage

Run it through scripts/evals with `run-ladder.sh session-control`; held-out cases run only with
`GENTS_EVAL_SPLITS=held_out`.
