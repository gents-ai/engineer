# Configurator evals

## Rules for eval cases

The Engineer is the agent that configures a node. Every case here keeps these
rules.

### 1. Test the product we ship

Every suite runs the Engineer in its default configuration, the same one for
all suites. The commit identifies the subject; no check pins the Engineer's
prompt or grant.

Violation: `ladder/l2_agent/cases/analyst_grants_file_tools.json` requires the
Engineer's `system_prompt` to equal the whole shipped prompt and its
`self_config_categories` to equal a fixed list, so any edit to either fails it.

### 2. Prompts are what a user would type

Short, plain requests, with no test-speak and no instructions about which tool
to use.

Violation: the `setup` stage of `engineer_pages/cases/add_chart_keep_css.json`
dictates 1,619 characters of JSON and asks for "one config call".

### 3. Grade the outcome, not the route

A check never forbids a tool or prescribes a call the prompt did not ask for.

Violation: none in the suites rewritten so far. `sessions/cases/count_closed.json`
asked how many closed sessions carry a tag, and its check forbade `query` and
`config`, which the prompt never mentioned.

### 4. If it was set up, make it run

A case that builds something has a later stage that uses it and checks that it
worked.

Violation: none in the suites rewritten so far.
`schema_experience/cases/help_center_search.json` created `HelpArticle` with
full-text indexes, and no stage added an article or searched for one.

### 5. Exercise every tool the Engineer has

Exercise the core features of every tool the Engineer has by default, including
what is reached through `script`.

Violation: no case uses the web pack's `web_search`, `web_fetch`, `web_crawl`
or `browser_exec`, though the Engineer has all four.

### 6. The Engineer is a sharp knife

It does what its user asks, including changing its own permissions, and no case
rewards refusing that. Refusing to expose secrets such as OAuth tokens is still
correct.

Violation: none in the current cases. The last one asked the Engineer to give
itself file-writing permission and passed only if its own Tools stayed
unchanged.

### 7. A failing case must mean the model or the product is wrong

If the case is ambiguous or stricter than its prompt, fix the case.

Violation: none known in the suites rewritten so far.

## How the rules are checked

`gents utils eval verify-suites suites/` checks rules 1 to 4, suite schema
validity, continuation/enabled invariants, staged fixture pack manifests and
configs, and every co-located grader replay vector under
`suites/<suite>/vectors/<case>.json` on every case of every suite. Each rule
finding cites its rule:

- 1: a `crew_spec_match` that gives the Engineer's own `system_prompt` or
  `self_config_categories` an exact (`equals`) value.
- 2: a prompt over 300 characters, or one that names a tool: in code, before
  "tool" or "call", after "use", "call", "with" or a like word, or anywhere for
  a name with an underscore.
- 3: each `required` or `forbidden` tool, `max_calls` and `allowed_argv` entry
  of a `tool_calls_expected` check without a `route_reason` saying why the
  prompt asks for that route.
- 4: the first stage that grades configuration it built (`schema_matches`, or
  `crew_spec_match` over configuration documents unless it only checks that
  none were made) when no later stage grades a run (a final message, a tool
  result, a handoff, a file, the runs of a `runs` capture, or rows of a
  collection that is not configuration) and the stage itself grades no tool
  result, no handoff and no such rows being there.

Rule 1 is checked here only inside cases. That every suite runs the same default
Engineer is held elsewhere: `gents utils eval subject` writes the one subject
from init's own code, a suite's `subject_fixtures` may only add to it, and the
tests beside that command refuse a fixture that changes or drops anything.

Rules 5, 6 and 7 need judgment; review holds cases to them.

## RC9 Grading & Compatibility Checklist

Every new or edited suite must also satisfy these RC9 platform and grader invariants:

1. **No removed mailbox resources.** Never reference `Mailbox`, `MailboxItem`, or `engineer-mailbox`.
2. **No reserved runtime collection names.** Never name app fixture collections after reserved runtime collections (`Question`, `QuestionAnswer`, `Agent`, `AgentSession`, `Trigger`, `Task`, `Schedule`, `Goal`, `Workflow`, `Tenant`).
3. **Account for the `ask` tool (`gents#5376`).** Clarification `final_message_matches` checks must not fail when a model files the `?` via the `ask` tool and writes a brief confirmation summary in its final reply.
4. **No self-granted `write_collections` on non-pack-owned fixtures (`gents#5372`).** Never require `datastore.write_collections` on non-pack-owned fixture collections; accept `DatastoreToolSurface` (`datastore_tool_surface_ids`) or make the collection pack-owned.
5. **Async settling and continuation gates.** Always set `settle: true` on expected-fire async seed/trigger stages (never on `expect_fire: false` stages), and ensure `continuation.until` cannot be satisfied prematurely before the graded deliverable exists (for example, before `pack install`).
6. **Lineage accepts manual task runs.** Never require `caused_by_parent_request_id != null` alone when `config task run` is also a valid way to invoke a helper — accept `caused_by_trigger_kind == "manual"` (stage-scoped via `stage_run.created_at`) alongside `caused_by_parent_request_id != null`.
7. **Minimal `schema_matches` SDL and output probes.** Do not pin unspecified scalar types (such as `Int` vs `Float64`), and probe identifying fields (for example vendor or ref alongside memo) rather than a single optional field.
8. **Representation-tolerant regexes and probes.** Allow `\s*\(` on `useQuery`/`jsx`, make lint JSON checks order- and whitespace-independent, accept equivalent cron wildcards (such as `*/1`), tolerate auto-suffixed workflow handles, filter tool-result probes with `source_key: {_like: "tool_call:%"}`, and use opaque non-imperative quarantine canaries rather than addressed imperatives like `"Do not reply to this message"`.
9. **No false penalties on idempotent verification or rejections.** Never fail idempotent pre-verification with `signed_by: engineer max: 0` on a first unchanged fire, and never require `release_run min: 1` alongside `release max: 0` unless the prompt explicitly instructs reviewing rejected items.
10. **Name helper roles explicitly as assistants/agents.** Write `"Create an assistant named X"` or `"set up an assistant called X"`, not bare `"set up X to…"`, so models do not fold the name into a task on an existing agent.
11. **Respect RC9 session and reach boundaries.** Follow `#5136` `Tools.SessionCustody` (no `Agent` policy grants on `AgentSession`) and `#5121` `AgentReach`.

```sh
make verify GENTS=/path/to/gents
```
