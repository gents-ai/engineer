# Organization lifecycle

The Engineer maintains an organization's policy worksheet through hiring,
publishing, team changes and departures. Employees and agents have separate
DIDs. A document is readable when an actor belongs to any team in its
audience. Physical assets have a custodian or are in stock. Custody carries
no document permissions.

Two cases also maintain operator tickets and decision histories. An approval
or revocation identifies the device, its registered owner and the requester.
Holding a device does not make its custodian its owner.
A refused decision leaves the ticket unchanged. Re-enrollment creates a fresh
ticket and preserves the revocation history.

After each stage the verifier checks the membership rows, documents, document
audiences and asset register against the requested state. For every actor
seen so far and every current document, it counts the corresponding row in
the Engineer's signed access review. An allowed pair must occur exactly once
and a denied pair must be absent. The complete row count catches unknown
actors or documents. A second count verifies the signer. Departed actors
remain in the comparison even when their expected set is empty.

The suite uses the native Engineer with command execution off; the Engineer
writes application collections through scoped `DatastoreToolSurface` tools
(`create`/`upsert`/`update`/`delete`/`query`) attached via
`datastore_tool_surface_ids`. The worksheet
models policy administration; runtime enforcement across devices is a
separate property. The onboarding and asset-return tasks draw on
[WorkArena](https://github.com/ServiceNow/WorkArena/tree/main/src/browsergym/workarena/tasks/compositional).

`regional-energy-grid-reorg` (`train`) adds running automation to the worksheet. The operating rules
are in seeded GridCharter records, where a later charter corrects an earlier threshold. The Engineer
builds two dispatchers and a contractor's scheduled forecast, then carries out a split into three
regions: open log entries move and closed ones stay, an analyst is promoted, one person holds two
crews. The contractor and the contractor's agent then leave, and the next scheduled forecast must
still go out, signed by the agent that took over. Outages seeded before and after the split, and the
schedule fired before and after the offboarding, check the result. Its vectors are under `vectors/`.
