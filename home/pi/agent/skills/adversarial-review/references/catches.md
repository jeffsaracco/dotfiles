# Work-type questions

Load only the sections relevant to the change. These are investigation prompts, not evidence of bugs or instructions to add a guard every time a pattern matches.

## Cleanup, refactoring and feature flags

- Is the supposedly dead field or helper read by a caller, generator, build variant, persisted-data reader, or external consumer?
- Does removing a gate expose code to inputs or lifecycle states it did not previously see? Check actual rollout and binding kill-switch requirements.
- Can an always-true gate or duplicate source of truth be deleted instead of preserved as a constant? Conversely, does the proposed deletion remove necessary compatibility or test seams?
- Is defensive plumbing compensating for the wrong call boundary? Check the callee before adding a rescue, retry, nullable value or permissive mock.
- Are there unreachable defensive branches (fallback, nil, or rescue paths already prevented by callers or types) that can be deleted rather than kept?
- Does telemetry or consent state gate a functional code path or cause an early return instead of isolating telemetry side effects?
- After a pivot, do the tests and PR description still describe the actual diff?

## Schema, persistence and coordinated PRs

- Which producers emit the changed field and which consumers read it, including stored historical values, telemetry queries and other repositories?
- Compare actual sibling code for absent, unset, explicit-empty and fallback values. Descriptions are not evidence that the two sides agree.
- Do enum meanings, feature-flag scope and serialized defaults match across the boundary? What happens while only one side has deployed?
- Is migration or rollout ordering required? Prefer a supported compatibility window to assuming simultaneous deployment.

## Lifecycle, concurrency and process boundaries

- Follow the relevant guarantee through setup, execution, fallback, publication and finalization. Does the deadline/cancellation reach the final consumer?
- Can success be recorded before the final failure or side effect? Would retry, redelivery, or reordering duplicate an operation or act on a newer request? Check identity and idempotency before recommending retries.
- When one of two known inputs is unavailable, can the reader account for both in the output and any reported denominator, without treating missing data as success?
- Can out-of-order async refreshes overwrite newer state, or can a post-write ack failure leave callers assuming durability that never landed?
- Does a filtered-empty result mean "none" to this caller, or does it mean "all"?
- At a process boundary, what actually travels in argv, stdin and the inherited environment? Does validation hold at the consumer, including path interpretation and the complete serialized size?

## Performance and dependencies

- Does caching preserve the actual key, freshness, authorization and side-effect contract? Is added parallelism bounded by the caller's real capacity?
- Does a dependency bump change defaults or relied-on behavior despite compatible signatures? When removing a fork, which local patches disappear?
- Are latency/load claims supported at the actual entry point rather than by a mocked or unusually small fixture? For a loop that calls an external service, estimate total requests and elapsed time at a realistic input size, including retries, backoff and concurrency.

## Test evidence

- What broken implementation would still pass the test? Is it registered, does it reach the changed entry point, and does it observe the caller-visible result?
- Do mocks erase the distinction being tested? Do async assertions run after the required completion barrier? Is a compatibility claim exercised by the real parser?
- Are HTML, JSON, or mock test stand-ins hand-written guesses that have drifted from real producer output?

## Project fit

- Does the change advance the linked Issue's outcome within the stated scope, or miss part of its closing Issue's outcome without stating it is a partial slice?
- If this is a non-final slice while sibling work stays open, does it use a case-insensitive closing keyword (`close[sd]?`, `fix(e[sd])?`, `resolve[sd]?`) or structured closing link that would close the shared Issue early once merged to the default branch? Use `Part of` or `Refs` instead.
- Does it contradict an active authorized decision on the Issue, its parent chain, or a design doc (checking whether a later authorized comment reversed it), or build on a parent closed as not planned/descoped?
- Does the PR only overlap a merged or authority-approved open sibling in complementary work? Keep a brief merge-coordination note when useful, but do not report overlap alone as a defect.
- Does it actually repeat an outcome or implementation that a merged or authority-approved open sibling already supplies (an unapproved open competing PR is unverified context, not a defect), or create a behavior, schema, compatibility, or deploy seam that requires a change in this PR? Treat those concrete conflicts as findings.
- Does it omit a provisioned secret/target recorded on a linked or sibling tracking Issue or land ahead of an open `blockedBy` Issue without being safe alone? A mere overlap is not a blocker.
