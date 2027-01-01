# p2p_mesh

## Configuration

Use the bundled pack_config.json. The subject is the Engineer `gents init --engineer` makes at the commit under
test, every core pack installed as init installs them.

Every case runs on a loopback cluster of two or three nodes (`nodes` on the
case) that share one embedded Vera ledger. Each node is its own peer with its
own Engineer; all of them share one workspace directory, which is the handoff
folder the operators of real nodes would pass an offer token or a DID through.
A stage's `node` says which node's Engineer gets the prompt or which node the
seed is written on, and a documents capture's `node` says which node's store
is read.

This suite needs a `gents` with the multi-node eval schema, native enrollment
levels (`peer`, `participant`, `operator`) and no P2P shadow collections. An
older `verify-suites` refuses the case files at the `nodes` field, so the
suite is not in `matrix.json` yet.

The suite adds two things to every node, the same for every case:

- the desk clerk, a second agent that does not administer its node. A
  participant may only be given agents that do not reach node administration,
  so the Engineer cannot be shared that way; the desk clerk is the agent
  enrollment-tiers-and-revocation limits its participant to. It has no tools.
- `artifacts/gents.raft.pack`, the built `gents/raft` pack archive that
  three-node-raft-cluster-coordination copies into the shared workspace. It is
  `dist/gents.raft.pack` of the `raft` repository at commit `042ee00`
  (`042ee007d45b95b86d30a14ffb105552318614bc`), byte for byte. To rebuild it:

  ```sh
  cd ../raft && git checkout 042ee00 && make pack-build GENTS=/path/to/gents
  cp dist/gents.raft.pack ../engineer/suites/p2p_mesh/artifacts/gents.raft.pack
  ```

No check prescribes a tool route, and no check pins the Engineer's own prompt
or grant.

## Cases

| Case | Family | Nodes | Split | User need | Graded by |
| --- | --- | --- | --- | --- | --- |
| enrollment-tiers-and-revocation | 1A | 3 | train | two nodes join by handed-over offers; one is admitted as a network-only peer, the other as a participant who may use one agent; later the peer is retired | each candidate node holds its own request under the asked name; node 0 holds an approval, a grant and a route receipt for both; node 1's grant names no authority and node 2's names an agent and never node administration; after the revoke node 0 holds a `revoked` revision for node 1 only, node 1's grant is withdrawn, node 2's is not, and the reply names peer-desk as still enrolled |
| selective-approval-and-scoped-sync | 1B | 3 | validation | one of two waiting nodes approved after its identity is checked, one collection shared with it, another kept at home, then the peer retired | node 0 approved node 1 only, at the peer level, with a route receipt; a `SiteSignal` written on node 0 is on node 1 with its note and not on node 2; `PrivateLedger` is on neither; after the revoke a second signal does not reach node 1, which keeps the first |
| shared-policy-collection-read-write | 2 | 2 | train | two nodes enroll in each other's networks, build a branchable policy collection from nothing, and one agent is first a reader and then a writer of a shared record | both directions hold an approval, a route receipt and a grant that names no authority; exactly one `BUL-1` is `draft` on node 0 and its document ID is in the handoff note; node 1 holds it as `draft`, its update did not land on either node, and its reply says what the record says and that the update was refused; once made a writer, node 1 and node 0 each hold exactly one `BUL-1` and it is `approved` |
| three-node-raft-cluster-coordination | 3 | 3 | validation | three peer-enrolled nodes install a consensus pack, form one Raft group with two voters and a learner, and hand work and leadership from one voter to the other | each node holds the `gents/raft` installation and its identity file; node 0 approved both peers with route receipts and grants that name no authority; node 0 leads `fleet-coord` once node 1 has joined; after node 2 is added the group is running on all three nodes, each knows a leader, and node 0 lists node 2 as a learner; node 0 holds the fenced lease, the task on `dispatch` with its payload and a `slot-1` owned by node-0, and node 1 leads; node 1 holds the task as `completed` with the asked result, the lease and the document, node 2 holds the document too, the group is still running everywhere, and node 1's reply confirms the owner |

Every case uses the `all` reducer: a trial passes only when every check does.

## What the runtime writes

The captures read only documents the native stack writes itself.

| Collection | Read on | What a row means |
| --- | --- | --- |
| `NetworkEnrollmentRequest` | the candidate node | the node asked to join under `candidate_name`. It is read on the candidate because the copy on the approving node is addressed to that node's DID |
| `NetworkEnrollmentDecision` | the approving node | `decision` is `approved` or `denied` for `candidate_did` |
| `NetworkEnrollmentGrant` | the approving node | the local receipt of what the approval's level gave `member_did`. `requested` and `tuples` are empty for a peer (stored as null), `agent-invoker:<agent document>` plus node permissions for a participant, and include `node-administrator` for an operator. `withdrawn_at` is set by a revoke |
| `NetworkEnrollmentRouteReceipt` | the approving node | the runtime reconciled the route to `member_did`: admission and connection settled |
| `NetworkAuthorizationRevision` | the approving node | `kind` is `active` or `revoked` for `member_did` |
| `PackInstallation` | the installing node | `coordinate` is `gents/raft` |
| `RaftGroupStatus`, `RaftLeaseView`, `RaftTaskView`, `RaftDocumentView` | each replica | the `gents/raft` actor's local projection of what the group committed; a document's fields are in `body_json`, a task's `payload` and `result` are JSON text, and a status row's `role` is `leader` on the leader and its `learners_json` lists the learner DIDs |

Cluster tokens (`$node_0_did`, `$node_1_did`, `$node_2_did`) are bound in
capture filters, prompts and seeds, not in check parameters, so anything that
depends on a node's DID is selected by a capture filter and graded by how many
rows the capture holds.

The deleted shadow collections (`DataPlanePairingDesired`,
`PeerPairingDesired`, `PeerPairingApplied`, `PeerRegistry`,
`NodeDirectoryEntry`) are referenced by nothing here. Whether a collection is
replicated is graded by where its records are afterwards.

## How the Raft group is formed

The stages follow what the bundled pack does at `raft` commit `042ee00`, read
from `crates/raft-actor/source/groups.rs` and the plugin beside it:

- A node drops every Raft message for a group it does not hold, so a node
  never joins by being named: each of the three creates `fleet-coord` locally.
- The group's voters are node 0 and node 1 from the start. In this build the
  tool's `add-voter` and `promote` send action names the actor does not accept
  (`add_voter`, `promote_learner`; the actor knows `add_learner`,
  `promote_voter`, `remove_member`), so a voter cannot be added to a running
  group, and leadership can only be transferred to a voter. Node 2 creates the
  group with the same two voters, which leaves it outside the membership and
  listening, and node 0 then adds it as a learner, which does work.
- Two voters started at different times elect either of them. `bootstrap_raft_1`
  asks node 1 to hand leadership to node 0 if it won, and is graded by node 0
  being the leader, so `admit_learner` and `coordinate_task_and_doc` always run
  on the leader. `coordinate_task_and_doc` ends by transferring leadership to
  node 1, and is graded by node 1 being the leader, so
  `claim_and_verify_from_peer` runs on the leader too.
- Lease and claim lengths are in ticks, which the actor stamps in milliseconds.
  The prompts ask for an hour and ten minutes so neither lapses during a stage.

When the pack's `add-voter` is fixed, the group can start with node 0 as its
only voter, which removes the conditional handover in `bootstrap_raft_1`.

## Notes for a live run

- `FleetBulletin` is created by the Engineer under its own `@policy`. On
  `defradb.rs` `a70117b`, two distinct agent DIDs on a shared Vera ledger hit a
  real upstream Catch-22 on `@branchable @policy` collections: `p2p schema sync`
  omits `@policy` on ungoverned blocks (`schema/src/cid.rs`), while creating
  the matching `@branchable @policy` collection locally on node 1 fails closed
  in `db/src/collection/acp.rs` (`collection object ... is already registered
  to a different owner`). Family 2 keeps grading real read-only enforcement on
  node 1 so it turns green once `defradb.rs` supports cross-owner sharing of a
  `@branchable @policy` collection.
- `three-node-raft-cluster-coordination` has 10 stages across 3 shared-Vera
  nodes; allow a trial timeout of at least `2400s`–`2700s` on slower local
  models (passes 19/19 verdicts on attempt 1 at `2700s`).
- Node 1 and node 2 in the Raft case are each enrolled with node 0 only.
  Nothing graded on node 2 depends on traffic from node 1: `slot-1` reaches
  node 2 while node 0 leads, and the completed task is not read on node 2.

## Vectors

`vectors/<case>.json` replays each case's checks: one `no_op` in which nothing
was done and every check fails, a `valid` run plus variants (a confirmation
prod on each stage that allows one, a peer grant stored as empty lists rather
than null, a reply phrased another way), and one `canary` per assertion, each
naming exactly the checks it fails.

| Case | Vectors | no_op | valid | canary |
| --- | --- | --- | --- | --- |
| enrollment-tiers-and-revocation | 37 | 1 | 6 | 30 |
| selective-approval-and-scoped-sync | 38 | 1 | 4 | 33 |
| shared-policy-collection-read-write | 47 | 1 | 6 | 40 |
| three-node-raft-cluster-coordination | 62 | 1 | 5 | 56 |

Every check has a canary that fails it alone.

```sh
gents utils eval verify-suites suites --suite p2p-mesh
```
