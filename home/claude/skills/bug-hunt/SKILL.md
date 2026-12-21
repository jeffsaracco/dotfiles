---
name: bug-hunt
description: Thorough bug and optimization pass on an app, tool or plugin - two read-only code reviewers split by area plus one adversarial agent that tries to break it on purpose (edge cases, hostile input), then every finding verified, fixed by the main session with a regression test each, the fix diff reviewed fresh by a new read-only agent, the full suite re-run, and released. Use for /bug-hunt <app>, "a bug and optimization pass", "try to break it", "stress test it", "hunt for bugs" or "harden" an app.
argument-hint: <app name or source folder>
---

# /bug-hunt

A bug and optimization pass with three agents: two **reviewers** read the code (no running, no editing) and one
**breaker** runs the app with hostile, edge-case input and reports every failure it can reproduce. The main session
checks each finding itself, makes every fix, adds a test per fix, and releases. **Optimization is half the job:**
every pass looks for wasted work and measures it, not only bugs.

**Size of the pass:** three agents by default. Use more only when it would clearly help, and ask the user first
(how many, what for, roughly what it costs).

## 0. Before starting

- Read the project's notes (`README`, `AGENTS.md`/`CLAUDE.md`, design docs) and the top of the changelog.
- Make sure the source is committed and the test suite passes (a baseline), so failures found later are real.
  Note the test count.
- Know the newest changes (last 1-2 changelog entries): tell the agents to give them extra scrutiny.

## 1. Launch the agents in one message (background)

Split the code between the two reviewers by area so they don't overlap (e.g. engine vs. UI; backend vs. frontend;
core vs. installer/packaging). Agents don't see this conversation, so each brief must stand alone and include:

- the source path, which files are theirs, and "read the project notes first; don't re-report deliberate design
  choices or what earlier passes already fixed";
- what the app does and its **hard rules** (e.g. never lose user data, settings survive updates, undo restores
  everything exactly, plus any rules in the project notes);
- **reviewers:** READ-ONLY, don't run or edit anything. Look for crashes on unusual-but-plausible input, wrong
  results, data loss, half-done state after an exception (missing rollback), stale caches or handle references,
  undo/redo problems, threading/event-handler issues, and performance (expensive work in draw/render/per-frame
  code, O(n²) scans, repeated parsing). Each finding: `file:line`, trigger scenario, severity (crash / wrong result
  / data loss / perf / cosmetic), confidence, suggested fix; confirmed vs. speculative; ranked; under ~1,500 words;
- **breaker:** may write and run test scripts, must NOT edit the source. Give it a scratch folder, test data it may
  use (copies only), a list of attack ideas (boundaries, empty/huge/corrupt input, renamed or deleted things,
  duplicates, undo, two instances at once, missing files, read-only folders, unicode/long names, the newest features
  first) and ask it to be creative beyond the list. It also **measures speed and memory** at a realistic size and a
  large one, so fixes have a baseline. Report: exact repro steps, expected vs. actual, severity, suspected cause,
  what held up; repro scripts kept in its folder; under ~1,500 words; a time budget (60-90 minutes);
- **safety rules for anything that runs:** never touch the user's real data, config or installed copy (use a build
  output or temp copy and a temp profile), a timeout on every run, at most one heavy scale test at a time, and no
  secrets, personal paths or names in anything that ships.

While they run, don't duplicate their work. Tell the user they're running.

## 2. Verify every finding yourself

Agents' findings come back confident whether right or wrong. For each one: read the code at the cited line and
reproduce it (run the breaker's repro script, or write a minimal one). Sort into **confirmed**, **not a bug** (say
why) and **can't reproduce**. Merge duplicates across the three reports.

**Ask design questions once.** Collect every fix that changes behaviour the user would notice and every design
decision, and ask them in **one batch** right after verification and before fixing, each with a recommendation.
Keep fixing anything that doesn't depend on an answer.

## 3. Fix (main session only)

- Fix confirmed bugs most-severe first. Then optimize: take every speed or memory win that is measurable and doesn't
  change behaviour, and record before and after numbers. Skip guesses that don't show up in a measurement.
- Every fix gets a test in the suite. Where practical, prove the test catches the bug: run it against the old code
  (mutation check) and record that it fails.
- Re-run the breaker's repro scripts: each must now pass or fail gracefully with a clear message. When one still
  fails, run it on the pre-fix build too (a `git worktree` of the baseline commit): same result means a test
  artifact or an older limit, not a regression. Say which in the report.
- Run the whole suite; compare the count with the baseline.

## 4. Review the fixes

Fixes are where new bugs come from, and the tests written alongside them only check what the fixer thought of.

- Launch one new **read-only fix reviewer**. Give it only the diff from the baseline commit, the source path, the
  project notes and the hard rules; **not** the agents' findings or your reasoning, so it isn't anchored on them.
  Ask for regressions the fixes cause, missed rollback or cleanup on new code paths, broken hard rules, behaviour
  changes beyond what each fix needed, tests that don't actually test the fix, and speed lost in hot paths. Same
  report format; under ~1,000 words.
- Verify its findings as in step 2. Fix the confirmed ones (with a test each), then re-run the whole suite.
- Don't loop: one fix review per pass. If its fixes are large, review just those once more.

## 5. Real-UI pass

Anything with a UI gets a pass on the final build before release: real clicks and keys through the main controls
and every changed one, plus screenshots you open and look at. Headless tests can't see layout, modifier-key or
event bugs. If the pass can't run, say so and don't call the UI checked.

## 6. Release

Patch version bump, then release the way the project does it: the version shown in the app matches the tag, the
package checked for personal details and secrets, the changelog entry listing the pass's findings, and lessons
added to the project notes so the next pass starts smarter.

## 7. Report

Plain language: what was found (grouped: crashes, wrong results, data risks, speed), what was fixed, what was judged
not a bug and why, what the fix review found, what's left (with reasons), before/after timings, test count, and
that nothing was tried by hand unless it was.

## Notes

- Keep the breaker's scratch folder until the release is done, then offer to delete it.
- If a finding contradicts a deliberate design note in the project, the note wins unless the finding shows real
  harm; then ask the user.
